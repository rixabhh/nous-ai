import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/core/models/chat_models.dart';
import 'package:nous/features/providers/data/provider_failover.dart';
import 'package:nous/features/providers/data/sse_parser.dart';
import 'package:nous/features/providers/domain/ai_provider.dart';

void main() {
  const request = ChatRequest(
    messages: [
      ChatMessage(id: 'user', role: MessageRole.user, content: 'Hello'),
    ],
    model: 'ignored',
    params: GenerationParams(),
  );

  test('rate limit cools down primary and streams the backup', () async {
    final now = DateTime.utc(2026, 12, 4, 10);
    final cooldowns = <String, int>{};
    final primary = _FakeStreamingProvider(
      id: 'primary',
      events: const [
        StreamErrorEvent(
          'rate limited',
          kind: StreamErrorKind.rateLimited,
          retryAfterSeconds: 90,
        ),
      ],
    );
    final backup = _FakeStreamingProvider(
      id: 'backup',
      events: const [TextDeltaEvent('Recovered'), StreamDoneEvent()],
    );
    final provider = FailoverAIProvider(
      attempts: [
        ProviderAttempt(
          provider: primary,
          model: 'primary-model',
          params: const GenerationParams(maxTokens: 100),
        ),
        ProviderAttempt(
          provider: backup,
          model: 'backup-model',
          params: const GenerationParams(maxTokens: 200),
        ),
      ],
      writeCooldown: (id, until) async => cooldowns[id] = until,
      now: () => now,
    );

    final events = await provider.streamMessage(request).toList();

    expect(events.whereType<TextDeltaEvent>().single.text, 'Recovered');
    expect(primary.requests.single.model, 'primary-model');
    expect(backup.requests.single.model, 'backup-model');
    expect(backup.requests.single.params.maxTokens, 200);
    expect(
      cooldowns['primary'],
      now.add(const Duration(seconds: 90)).millisecondsSinceEpoch ~/ 1000,
    );
  });

  test('daily quota cools down until the next UTC midnight', () async {
    final now = DateTime.utc(2026, 12, 4, 23, 59, 30);
    int? until;
    final provider = FailoverAIProvider(
      attempts: [
        ProviderAttempt(
          provider: _FakeStreamingProvider(
            id: 'daily',
            events: const [
              StreamErrorEvent(
                'daily quota exhausted',
                kind: StreamErrorKind.dailyQuota,
              ),
            ],
          ),
          model: 'model',
          params: const GenerationParams(),
        ),
      ],
      writeCooldown: (_, value) async => until = value,
      now: () => now,
    );

    await provider.streamMessage(request).drain<void>();

    expect(until, DateTime.utc(2026, 12, 5).millisecondsSinceEpoch ~/ 1000);
  });

  test('timeouts and server failures receive short backoffs', () async {
    final now = DateTime.utc(2026, 12, 4, 10);
    final cooldowns = <String, int>{};
    final provider = FailoverAIProvider(
      attempts: [
        ProviderAttempt(
          provider: _FakeStreamingProvider(
            id: 'timeout',
            events: const [
              StreamErrorEvent('timed out', kind: StreamErrorKind.timeout),
            ],
          ),
          model: 'a',
          params: const GenerationParams(),
        ),
        ProviderAttempt(
          provider: _FakeStreamingProvider(
            id: 'server',
            events: const [
              StreamErrorEvent('unavailable', kind: StreamErrorKind.server),
            ],
          ),
          model: 'b',
          params: const GenerationParams(),
        ),
      ],
      writeCooldown: (id, until) async => cooldowns[id] = until,
      now: () => now,
    );

    await provider.streamMessage(request).drain<void>();

    expect(
      cooldowns['timeout'],
      now.add(const Duration(seconds: 30)).millisecondsSinceEpoch ~/ 1000,
    );
    expect(
      cooldowns['server'],
      now.add(const Duration(seconds: 5)).millisecondsSinceEpoch ~/ 1000,
    );
  });

  test('never retries after response output has started', () async {
    final primary = _FakeStreamingProvider(
      id: 'primary',
      events: const [
        TextDeltaEvent('Partial'),
        StreamErrorEvent('failed', kind: StreamErrorKind.server),
      ],
    );
    final backup = _FakeStreamingProvider(
      id: 'backup',
      events: const [TextDeltaEvent('Duplicate'), StreamDoneEvent()],
    );
    final provider = FailoverAIProvider(
      attempts: [
        ProviderAttempt(
          provider: primary,
          model: 'a',
          params: const GenerationParams(),
        ),
        ProviderAttempt(
          provider: backup,
          model: 'b',
          params: const GenerationParams(),
        ),
      ],
      writeCooldown: (_, _) async {},
    );

    final events = await provider.streamMessage(request).toList();

    expect(events.whereType<TextDeltaEvent>().single.text, 'Partial');
    expect(events.last, isA<StreamErrorEvent>());
    expect(backup.requests, isEmpty);
  });

  test(
    'surfaces actionable final provider failure without raw details',
    () async {
      final provider = FailoverAIProvider(
        attempts: [
          ProviderAttempt(
            provider: _FakeStreamingProvider(
              id: 'OpenCode Zen',
              events: const [StreamErrorEvent('private upstream detail')],
            ),
            model: 'big-pickle',
            params: const GenerationParams(),
          ),
        ],
        writeCooldown: (_, _) async {},
      );

      final events = await provider.streamMessage(request).toList();
      final failure = events.whereType<StreamErrorEvent>().single;

      expect(failure.message, contains('rejected the selected model'));
      expect(failure.message, isNot(contains('private upstream detail')));
    },
  );

  test('explains a provider cooldown when no attempt is ready', () async {
    final provider = FailoverAIProvider(
      attempts: const [],
      writeCooldown: (_, _) async {},
      localFallback: () async => null,
      unavailableMessage: providerCooldownGuidance('OpenCode Zen', 28800),
    );

    final events = await provider.streamMessage(request).toList();
    final failure = events.whereType<StreamErrorEvent>().single;

    expect(failure.message, contains('OpenCode Zen'));
    expect(failure.message, contains('8h'));
    expect(failure.message, contains('choose another model'));
  });

  test('resolves local fallback only after cloud attempts fail', () async {
    var localResolved = 0;
    final local = _FakeStreamingProvider(
      id: 'local',
      events: const [TextDeltaEvent('Offline answer'), StreamDoneEvent()],
    );
    final provider = FailoverAIProvider(
      attempts: [
        ProviderAttempt(
          provider: _FakeStreamingProvider(
            id: 'cloud',
            events: const [
              StreamErrorEvent('offline', kind: StreamErrorKind.timeout),
            ],
          ),
          model: 'cloud-model',
          params: const GenerationParams(),
        ),
      ],
      writeCooldown: (_, _) async {},
      localFallback: () async {
        localResolved++;
        return ProviderAttempt(
          provider: local,
          model: 'local-model',
          params: const GenerationParams(maxTokens: 128),
          isLocal: true,
        );
      },
    );

    final events = await provider.streamMessage(request).toList();

    expect(localResolved, 1);
    expect(events.whereType<TextDeltaEvent>().single.text, 'Offline answer');
    expect(local.requests.single.model, 'local-model');
  });

  test(
    'classifies provider status and retry-after without exposing headers',
    () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/chat'),
        response: Response<void>(
          requestOptions: RequestOptions(path: '/chat'),
          statusCode: 429,
          headers: Headers.fromMap({
            'retry-after': ['75'],
          }),
        ),
        type: DioExceptionType.badResponse,
      );

      final event = providerStreamError(error, 'Requests per minute exceeded');

      expect(event.kind, StreamErrorKind.rateLimited);
      expect(event.retryAfterSeconds, 75);
    },
  );
}

class _FakeStreamingProvider implements AIProvider {
  _FakeStreamingProvider({required this.id, required this.events});

  final String id;
  final List<ChatStreamEvent> events;
  final List<ChatRequest> requests = [];

  @override
  String get configId => id;

  @override
  String get displayName => id;

  @override
  bool get supportsTools => true;

  @override
  bool get supportsVision => true;

  @override
  Future<List<String>> listModels() async => const ['model'];

  @override
  Stream<ChatStreamEvent> streamMessage(ChatRequest request) async* {
    requests.add(request);
    yield* Stream.fromIterable(events);
  }
}
