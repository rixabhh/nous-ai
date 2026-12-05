import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/core/db/app_database.dart';
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/core/storage/secure_keys.dart';
import 'package:nous/features/providers/application/providers_controller.dart';
import 'package:nous/features/providers/data/bounded_provider_request.dart';
import 'package:nous/features/providers/data/openai_compatible_provider.dart';
import 'package:nous/features/providers/domain/ai_provider.dart';
import 'package:nous/features/providers/domain/provider_config_policy.dart';
import 'package:nous/features/providers/domain/provider_types.dart';

void main() {
  test(
    'normalizes endpoints, capabilities, priorities, and secure keys',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final keyStore = _FakeSecureKeyStore();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          secureKeyStoreProvider.overrideWithValue(keyStore),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      final actions = container.read(providerActionsProvider);

      await actions.saveProvider(
        id: 'hosted',
        type: ProviderType.openai,
        name: '  Primary  ',
        baseUrl: 'https://API.OPENAI.com/v1/',
        defaultModel: ' gpt-4o ',
        params: const GenerationParams(
          temperature: 3,
          topP: -1,
          maxTokens: 100000,
        ),
        apiKey: ' secret ',
      );
      await actions.saveProvider(
        id: 'local',
        type: ProviderType.custom,
        name: 'Local server',
        baseUrl: 'http://192.168.1.5:11434/v1/',
        defaultModel: 'qwen3',
        params: const GenerationParams(),
      );

      var configs = await database.providerConfigsDao.getAll();
      expect(configs.map((config) => config.id), ['hosted', 'local']);
      expect(configs.map((config) => config.priorityOrder), [0, 1]);
      expect(configs.first.name, 'Primary');
      expect(configs.first.baseUrl, 'https://api.openai.com/v1');
      expect(configs.first.supportsVision, isTrue);
      expect(configs.first.supportsJsonSchema, isTrue);
      expect(configs.first.maxContextTokens, 32768);
      expect(keyStore.keys['hosted'], 'secret');
      final params = GenerationParams.fromJson(
        jsonDecode(configs.first.paramsJson) as Map<String, dynamic>,
      );
      expect(params.temperature, 2);
      expect(params.topP, 0);
      expect(params.maxTokens, 32768);

      await actions.saveProvider(
        id: 'hosted',
        type: ProviderType.openai,
        name: 'Updated primary',
        baseUrl: configs.first.baseUrl,
        defaultModel: configs.first.defaultModel,
        params: params,
        apiKey: '',
      );
      configs = await database.providerConfigsDao.getAll();
      expect(configs.first.priorityOrder, 0);
      expect(keyStore.keys['hosted'], 'secret');

      keyStore.keys.remove('hosted');
      final visibleConfigs = await container.read(
        providerConfigsProvider.future,
      );
      expect(visibleConfigs.first.hasKey, isFalse);
      expect(
        await container
            .read(providerResolverProvider)
            .resolve(configId: 'hosted'),
        isNull,
      );
      keyStore.keys['hosted'] = 'secret';

      await actions.saveProvider(
        id: 'hosted',
        type: ProviderType.custom,
        name: 'Changed service',
        baseUrl: 'http://127.0.0.1:1234/v1',
        defaultModel: 'local-model',
        params: params,
        apiKey: '',
      );
      configs = await database.providerConfigsDao.getAll();
      expect(configs.first.type, 'custom');
      expect(configs.first.supportsVision, isFalse);
      expect(configs.first.supportsJsonSchema, isFalse);
      expect(keyStore.keys['hosted'], isNull);
      await expectLater(
        actions.saveProvider(
          id: 'local',
          type: ProviderType.groq,
          name: 'Needs a new key',
          baseUrl: ProviderType.groq.defaultBaseUrl,
          defaultModel: 'llama-3.3-70b-versatile',
          params: const GenerationParams(),
          apiKey: '',
        ),
        throwsStateError,
      );

      await actions.deleteProvider('hosted');
      configs = await database.providerConfigsDao.getAll();
      expect(configs.single.id, 'local');
      expect(configs.single.priorityOrder, 0);
      expect(configs.single.isDefault, isTrue);
      expect(keyStore.keys['hosted'], isNull);
    },
  );

  test('rejects unsafe hosted endpoints and unknown provider types', () {
    expect(
      () => ProviderConfigPolicy.normalizeBaseUrl(
        ProviderType.openai,
        'http://api.openai.com/v1',
      ),
      throwsFormatException,
    );
    expect(
      () => ProviderConfigPolicy.normalizeBaseUrl(
        ProviderType.custom,
        'https://user:pass@example.com/v1?token=secret',
      ),
      throwsFormatException,
    );
    expect(ProviderTypeX.tryFromId('future-provider'), isNull);
  });

  test('provider probe times out and never exposes raw errors', () async {
    final emptyMessage = await const ProviderConnectionProbe().call(
      _FakeProvider(() async => const []),
      model: 'test',
    );
    expect(emptyMessage, contains('did not return any models'));

    final timeoutMessage =
        await ProviderConnectionProbe(
          timeout: const Duration(milliseconds: 5),
        ).call(
          _FakeProvider(() => Completer<List<String>>().future),
          model: 'test',
        );
    expect(timeoutMessage, contains('did not respond in time'));

    final errorMessage = await const ProviderConnectionProbe().call(
      _FakeProvider(() => Future.error(StateError('secret-api-key'))),
      model: 'test',
    );
    expect(errorMessage, isNot(contains('secret-api-key')));
    expect(errorMessage, contains('could not verify'));

    final inferenceMessage = await const ProviderConnectionProbe().call(
      _FakeProvider(
        () async => const ['test'],
        events: const [StreamErrorEvent('private upstream detail')],
      ),
      model: 'test',
    );
    expect(inferenceMessage, contains('rejected the selected model'));
    expect(inferenceMessage, isNot(contains('private upstream detail')));

    final readyMessage = await const ProviderConnectionProbe().call(
      _FakeProvider(
        () async => const ['test'],
        events: const [TextDeltaEvent('OK'), StreamDoneEvent()],
      ),
      model: 'test',
    );
    expect(readyMessage, isNull);
  });

  test(
    'provider discovery bounds response bytes and blocks redirects',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        if (request.uri.path == '/redirect') {
          request.response.statusCode = HttpStatus.found;
          request.response.headers.set(HttpHeaders.locationHeader, '/ok');
        } else {
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            request.uri.path == '/large'
                ? jsonEncode({'data': List.filled(128, 'x').join()})
                : jsonEncode({'data': []}),
          );
        }
        await request.response.close();
      });
      final origin = 'http://${server.address.host}:${server.port}';
      final dio = Dio();

      expect(
        await getBoundedProviderJson(dio, '$origin/ok', headers: const {}),
        {'data': []},
      );
      expect(
        getBoundedProviderJson(
          dio,
          '$origin/large',
          headers: const {},
          maxBytes: 32,
        ),
        throwsFormatException,
      );
      expect(
        getBoundedProviderJson(dio, '$origin/redirect', headers: const {}),
        throwsA(isA<DioException>()),
      );
    },
  );

  test(
    'Nemotron action requests include NVIDIA tool parsing controls',
    () async {
      final requests = <Map<String, dynamic>>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        requests.add(
          jsonDecode(await utf8.decoder.bind(request).join())
              as Map<String, dynamic>,
        );
        request.response.headers.contentType = ContentType(
          'text',
          'event-stream',
        );
        request.response.write(
          'data: ${jsonEncode({
            'choices': [
              {
                'delta': {
                  'tool_calls': [
                    {
                      'index': 0,
                      'id': 'call-1',
                      'function': {'name': 'open_app', 'arguments': '{}'},
                    },
                  ],
                },
                'finish_reason': 'tool_calls',
              },
            ],
          })}\n\n',
        );
        request.response.write('data: [DONE]\n\n');
        await request.response.close();
      });

      final provider = OpenAiCompatibleProvider(
        configId: 'nim',
        type: ProviderType.nvidia,
        baseUrl: 'http://${server.address.address}:${server.port}/v1',
        apiKey: 'test-key',
      );
      const tool = ProviderToolSpec(
        name: 'open_app',
        description: 'Open an app',
        parameters: {'type': 'object'},
      );
      const user = ChatMessage(
        id: 'user',
        role: MessageRole.user,
        content: 'Open calculator',
      );

      await provider
          .streamMessage(
            const ChatRequest(
              messages: [user],
              model: 'nvidia/nemotron-3-ultra-550b-a55b',
              params: GenerationParams(),
              tools: [tool],
            ),
          )
          .drain<void>();
      await provider
          .streamMessage(
            const ChatRequest(
              messages: [
                user,
                ChatMessage(
                  id: 'assistant',
                  role: MessageRole.assistant,
                  content: '',
                  toolCalls: [
                    ToolCallInfo(
                      id: 'call-1',
                      name: 'open_app',
                      argumentsJson: '{}',
                    ),
                  ],
                ),
                ChatMessage(
                  id: 'tool',
                  role: MessageRole.tool,
                  content: 'Opened',
                  toolCallId: 'call-1',
                ),
              ],
              model: 'nvidia/nemotron-3-ultra-550b-a55b',
              params: GenerationParams(),
              tools: [tool],
            ),
          )
          .drain<void>();

      expect(requests, hasLength(2));
      expect(requests.first['tool_choice'], 'required');
      expect(requests.last['tool_choice'], 'auto');
      expect(requests.first['chat_template_kwargs'], {
        'enable_thinking': true,
        'force_nonempty_content': true,
      });
    },
  );

  test('failover resolver skips incompatible and cooling providers', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final keyStore = _FakeSecureKeyStore();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        secureKeyStoreProvider.overrideWithValue(keyStore),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });
    final actions = container.read(providerActionsProvider);
    await actions.saveProvider(
      id: 'text-only',
      type: ProviderType.custom,
      name: 'Text only',
      baseUrl: 'http://127.0.0.1:11434/v1',
      defaultModel: 'local',
      params: const GenerationParams(),
    );
    await actions.saveProvider(
      id: 'vision',
      type: ProviderType.openai,
      name: 'Vision',
      baseUrl: ProviderType.openai.defaultBaseUrl,
      defaultModel: 'gpt-4o',
      params: const GenerationParams(),
      apiKey: 'key',
    );

    final resolver = container.read(providerResolverProvider);
    final visionRoute = await resolver.resolveFailover(
      configId: 'text-only',
      needsVision: true,
    );
    expect(visionRoute?.provider.configId, 'vision');

    await database.providerConfigsDao.setCooldown(
      'vision',
      DateTime.now().add(const Duration(minutes: 5)).millisecondsSinceEpoch ~/
          1000,
    );
    expect(
      await resolver.resolveFailover(configId: 'text-only', needsVision: true),
      isNull,
    );
  });

  test(
    'provider order is the real default and preserves model capabilities',
    () async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final keyStore = _FakeSecureKeyStore();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          secureKeyStoreProvider.overrideWithValue(keyStore),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await database.close();
      });
      final actions = container.read(providerActionsProvider);
      for (final id in ['a', 'b', 'c']) {
        await actions.saveProvider(
          id: id,
          type: ProviderType.custom,
          name: id.toUpperCase(),
          baseUrl: 'http://127.0.0.1:11434/v1',
          defaultModel: 'model-$id',
          params: const GenerationParams(),
          supportsVision: id == 'b',
          supportsJsonSchema: id == 'b',
          maxContextTokens: id == 'b' ? 65536 : 8192,
        );
      }

      await actions.setDefault('c');
      var configs = await database.providerConfigsDao.getAll();
      expect(configs.map((config) => config.id), ['c', 'a', 'b']);
      expect(configs.singleWhere((config) => config.isDefault).id, 'c');

      await actions.moveProvider(0, 2);
      configs = await database.providerConfigsDao.getAll();
      expect(configs.map((config) => config.id), ['a', 'b', 'c']);
      expect(configs.singleWhere((config) => config.isDefault).id, 'a');
      final capable = configs.singleWhere((config) => config.id == 'b');
      expect(capable.supportsVision, isTrue);
      expect(capable.supportsJsonSchema, isTrue);
      expect(capable.maxContextTokens, 65536);

      await actions.setEnabled('b', false);
      await database.providerConfigsDao.setCooldown('b', 9999999999);
      await actions.retryNow('b');
      configs = await database.providerConfigsDao.getAll();
      final paused = configs.singleWhere((config) => config.id == 'b');
      expect(paused.isEnabled, isFalse);
      expect(paused.cooldownUntilEpoch, 0);
      expect(
        await container
            .read(providerResolverProvider)
            .resolve(configId: 'missing'),
        isNull,
      );
    },
  );
}

class _FakeSecureKeyStore extends SecureKeyStore {
  final Map<String, String> keys = {};

  @override
  Future<String?> readProviderKey(String configId) async => keys[configId];

  @override
  Future<void> writeProviderKey(String configId, String key) async {
    keys[configId] = key;
  }

  @override
  Future<void> deleteProviderKey(String configId) async {
    keys.remove(configId);
  }
}

class _FakeProvider implements AIProvider {
  _FakeProvider(this._models, {this.events = const []});

  final Future<List<String>> Function() _models;
  final List<ChatStreamEvent> events;

  @override
  String get configId => 'fake';

  @override
  String get displayName => 'Fake';

  @override
  bool get supportsTools => false;

  @override
  bool get supportsVision => false;

  @override
  Future<List<String>> listModels() => _models();

  @override
  Stream<ChatStreamEvent> streamMessage(ChatRequest request) =>
      Stream.fromIterable(events);
}
