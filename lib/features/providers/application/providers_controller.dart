import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos.dart';
import '../../../core/models/chat_models.dart';
import '../../../core/storage/prefs_provider.dart';
import '../../../core/storage/secure_keys.dart';
import '../../agent/data/built_in_tools.dart';
import '../../agent/data/cron_task_store.dart';
import '../../agent/data/markdown_memory_store.dart';
import '../../agent/domain/agent_tool.dart';
import '../../conversations/application/conversations_controller.dart';
import '../../mcp/application/mcp_controller.dart';
import '../../mcp/data/mcp_connection_manager.dart';
import '../data/bounded_provider_request.dart';
import '../data/mock_provider.dart';
import '../data/provider_failover.dart';
import '../data/provider_registry.dart';
import '../domain/ai_provider.dart';
import '../domain/provider_config_policy.dart';
import '../domain/provider_types.dart';

/// Live list of configured providers (keys never included).
final providerConfigsProvider = StreamProvider<List<ProviderConfig>>((ref) {
  final store = ref.watch(secureKeyStoreProvider);
  return ref
      .watch(appDatabaseProvider)
      .providerConfigsDao
      .watchAll()
      .asyncMap(
        (configs) => Future.wait(
          configs.map((config) async {
            try {
              final key = await store.readProviderKey(config.id);
              return config.copyWith(hasKey: key?.isNotEmpty ?? false);
            } catch (_) {
              return config.copyWith(hasKey: false);
            }
          }),
        ),
      );
});

/// Default active provider config.
final activeProviderConfigProvider = FutureProvider<ProviderConfig?>((
  ref,
) async {
  return ref.watch(appDatabaseProvider).providerConfigsDao.getDefault();
});

/// Resolves stored configs (+ secure keys) into ready [AIProvider] instances.
class ProviderResolver {
  ProviderResolver(this._ref);

  final Ref _ref;

  /// Picks [configId] if given, otherwise the default provider.
  /// Returns null when nothing is configured.
  Future<AIProvider?> resolve({
    String? configId,
    bool requireEnabled = true,
  }) async {
    final dao = _ref.read(appDatabaseProvider).providerConfigsDao;
    ProviderConfig? config;
    if (configId != null) {
      final all = await dao.getAll();
      config = all.where((c) => c.id == configId).firstOrNull;
      if (config == null) return null;
    } else {
      config = await dao.getDefault();
    }
    if (config == null || (requireEnabled && !config.isEnabled)) return null;

    final type = ProviderTypeX.tryFromId(config.type);
    if (type == null) return null;

    try {
      final key = await _ref
          .read(secureKeyStoreProvider)
          .readProviderKey(config.id);
      if (!type.keyOptional && (key == null || key.trim().isEmpty)) {
        return null;
      }
      return ProviderRegistry.build(config, key);
    } catch (_) {
      return null;
    }
  }

  Future<ResolvedProviderRoute?> resolveFailover({
    required String configId,
    bool needsVision = false,
    bool needsJsonSchema = false,
    int minContextTokens = 0,
    LocalProviderFallback? localFallback,
  }) async {
    final dao = _ref.read(appDatabaseProvider).providerConfigsDao;
    final all = await dao.getAll();
    final selected = all.where((config) => config.id == configId).firstOrNull;
    if (selected == null) return null;

    final nowEpoch = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final selectedCooldownSeconds = selected.cooldownUntilEpoch - nowEpoch;
    final ordered = [selected, ...all.where((config) => config.id != configId)];
    final attempts = <ProviderAttempt>[];
    for (final config in ordered) {
      if (!config.isEnabled || config.cooldownUntilEpoch > nowEpoch) continue;
      if (needsVision && !config.supportsVision) continue;
      if (needsJsonSchema && !config.supportsJsonSchema) continue;
      if (config.maxContextTokens < minContextTokens) continue;

      final type = ProviderTypeX.tryFromId(config.type);
      if (type == null) continue;
      try {
        final key = await _ref
            .read(secureKeyStoreProvider)
            .readProviderKey(config.id);
        if (!type.keyOptional && (key == null || key.trim().isEmpty)) continue;
        final provider = ProviderRegistry.build(config, key);
        if (needsJsonSchema && !provider.supportsTools) continue;
        final model = config.defaultModel.trim().isNotEmpty
            ? config.defaultModel.trim()
            : type.suggestedModels.firstOrNull;
        if (model == null) continue;
        attempts.add(
          ProviderAttempt(
            provider: provider,
            model: model,
            params: _paramsFromConfig(config),
          ),
        );
      } catch (_) {
        continue;
      }
    }

    if (attempts.isEmpty && localFallback == null) return null;
    return ResolvedProviderRoute(
      provider: FailoverAIProvider(
        attempts: attempts,
        writeCooldown: dao.setCooldown,
        localFallback: localFallback,
        unavailableMessage: selectedCooldownSeconds > 0
            ? providerCooldownGuidance(selected.name, selectedCooldownSeconds)
            : null,
      ),
      model: selected.defaultModel,
      params: _paramsFromConfig(selected),
    );
  }

  /// The built-in offline demo provider (not persisted).
  AIProvider mock() => const MockProvider();

  /// Available tools for this conversation's enabled MCP servers + built-in tools.
  Future<List<AgentTool>> availableTools(String conversationId) async {
    final db = _ref.read(appDatabaseProvider);
    final conv = await db.conversationsDao.getById(conversationId);
    final enabledServers = await db.mcpServersDao.getEnabled();
    final enabledServerIds = enabledServers.map((s) => s.id).toSet();

    Set<String> activeIds;
    if (conv != null && conv.enabledMcpServerIds.isNotEmpty) {
      activeIds = conv.enabledMcpServerIds.intersection(enabledServerIds);
    } else {
      activeIds = enabledServerIds;
    }

    final manager = _ref.read(mcpConnectionsProvider.notifier).manager;

    // Ensure enabled active servers are connected
    for (final server in enabledServers) {
      if (activeIds.contains(server.id)) {
        final conn = manager.connections[server.id];
        if (conn == null || conn.status != McpStatus.connected) {
          await manager.connect(server);
        }
      }
    }

    final memoryTools = _ref.read(markdownMemoryProvider.notifier).buildTools();
    final cronTools = _ref.read(cronTaskProvider.notifier).buildTools();
    final appDocuments = await getApplicationDocumentsDirectory();
    final workspace = Directory(p.join(appDocuments.path, 'agent_workspace'));
    await workspace.create(recursive: true);
    final prefs = _ref.read(sharedPreferencesProvider);
    final userApprovedRoots =
        prefs.getStringList('storage_allowed_folders') ?? const <String>[];
    final storageRoots = BuiltInTools.storageAllowedRoots(
      workspaceRoot: workspace.path,
      userApprovedRoots: userApprovedRoots,
    );
    final builtInTools = BuiltInTools.enabled(
      BuiltInTools.all(allowedRoots: storageRoots),
      filesystem: prefs.getBool('tool_filesystem') ?? true,
      webSearch: prefs.getBool('tool_websearch') ?? true,
      calculator: prefs.getBool('tool_calculator') ?? true,
    );

    return [
      ...memoryTools,
      ...cronTools,
      ...builtInTools,
      ...manager.toolsForServers(activeIds),
    ];
  }

  /// Forced MCP confirmations set.
  Future<Set<String>> forcedMcpConfirmations(String conversationId) async {
    final db = _ref.read(appDatabaseProvider);
    final enabledServers = await db.mcpServersDao.getEnabled();
    final result = <String>{};
    for (final server in enabledServers) {
      result.addAll(McpActions.forcedConfirmations(server));
    }
    return result;
  }

  /// The generation params stored on the config row.
  Future<GenerationParams> paramsFor(String configId) async {
    final all = await _ref
        .read(appDatabaseProvider)
        .providerConfigsDao
        .getAll();
    final config = all.where((c) => c.id == configId).firstOrNull;
    if (config == null) return const GenerationParams();
    return _paramsFromConfig(config);
  }

  static GenerationParams _paramsFromConfig(ProviderConfig config) {
    GenerationParams params;
    try {
      final decoded = jsonDecode(config.paramsJson);
      if (decoded is! Map<String, dynamic>) {
        return const GenerationParams();
      }
      params = GenerationParams.fromJson(decoded);
    } on FormatException {
      params = const GenerationParams();
    } on TypeError {
      params = const GenerationParams();
    }
    return ProviderConfigPolicy.normalizeParams(
      params,
      maxContextTokens: config.maxContextTokens,
    );
  }
}

class ResolvedProviderRoute {
  const ResolvedProviderRoute({
    required this.provider,
    required this.model,
    required this.params,
  });

  final AIProvider provider;
  final String model;
  final GenerationParams params;
}

class ProviderConnectionProbe {
  const ProviderConnectionProbe({this.timeout = const Duration(seconds: 30)});

  final Duration timeout;

  Future<String?> call(AIProvider provider, {required String model}) async {
    try {
      final models = await provider.listModels().timeout(timeout);
      if (models.isEmpty) {
        return 'The service responded but did not return any models. Check the address and account access.';
      }
      await for (final event
          in provider
              .streamMessage(
                ChatRequest(
                  messages: const [
                    ChatMessage(
                      id: 'connection-test',
                      role: MessageRole.user,
                      content: 'Reply OK.',
                    ),
                  ],
                  model: model,
                  params: const GenerationParams(temperature: 0, maxTokens: 8),
                ),
              )
              .timeout(timeout)) {
        if (event case StreamErrorEvent()) {
          return providerFailureGuidance(provider.displayName, event);
        }
        if (event is StreamDoneEvent) return null;
      }
      return 'The service connected, but the selected model did not answer. Choose another model and test again.';
    } on TimeoutException {
      return 'This service did not respond in time. Check the address and try again.';
    } catch (_) {
      return 'Nous could not verify this service. Check the address and key, then try again.';
    }
  }
}

final providerResolverProvider = Provider<ProviderResolver>(
  (ref) => ProviderResolver(ref),
);

/// CRUD actions for provider configs + their secure keys.
class ProviderActions {
  ProviderActions(this._ref);

  final Ref _ref;
  static const _uuid = Uuid();

  ProviderConfigsDao get _dao =>
      _ref.read(appDatabaseProvider).providerConfigsDao;

  Future<String> saveProvider({
    String? id,
    required ProviderType type,
    required String name,
    required String baseUrl,
    required String defaultModel,
    required GenerationParams params,
    String? apiKey, // null = keep existing / not set
    bool makeDefault = false,
    bool? supportsVision,
    bool? supportsJsonSchema,
    int? maxContextTokens,
  }) async {
    final configId = id ?? _uuid.v4();
    final normalizedName = name.trim();
    final normalizedModel = defaultModel.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (normalizedModel.isEmpty) {
      throw ArgumentError.value(
        defaultModel,
        'defaultModel',
        'must not be empty',
      );
    }
    final normalizedBaseUrl = ProviderConfigPolicy.normalizeBaseUrl(
      type,
      baseUrl,
    );
    final allBeforeSave = await _dao.getAll();
    final existing = allBeforeSave.where((c) => c.id == configId).firstOrNull;
    final sameType = existing == null || existing.type == type.id;
    final defaults = ProviderConfigPolicy.defaultsFor(type);
    final normalizedContextTokens = ProviderConfigPolicy.normalizeContextLimit(
      maxContextTokens ??
          (sameType
              ? existing?.maxContextTokens ?? defaults.maxContextTokens
              : defaults.maxContextTokens),
    );
    final normalizedParams = ProviderConfigPolicy.normalizeParams(
      params,
      maxContextTokens: normalizedContextTokens,
    );
    final nextPriority = allBeforeSave.fold<int>(
      0,
      (next, config) =>
          config.priorityOrder >= next ? config.priorityOrder + 1 : next,
    );

    final store = _ref.read(secureKeyStoreProvider);
    final previousKey = await store.readProviderKey(configId);
    final newKey = apiKey?.trim() ?? '';
    final hasNewKey = newKey.isNotEmpty;
    final effectiveHasKey =
        hasNewKey || (sameType && (previousKey?.isNotEmpty ?? false));
    if (!type.keyOptional && !effectiveHasKey) {
      throw StateError('An API key is required for this service.');
    }
    final keyChanged =
        hasNewKey || (!sameType && (previousKey?.isNotEmpty ?? false));
    if (hasNewKey) {
      await store.writeProviderKey(configId, newKey);
    } else if (!sameType) {
      await store.deleteProviderKey(configId);
    }

    try {
      await _dao.upsert(
        ProviderConfigsCompanion.insert(
          id: configId,
          type: type.id,
          name: normalizedName,
          baseUrl: Value(normalizedBaseUrl),
          defaultModel: Value(normalizedModel),
          paramsJson: Value(jsonEncode(normalizedParams.toJson())),
          hasKey: Value(effectiveHasKey),
          priorityOrder: Value(existing?.priorityOrder ?? nextPriority),
          supportsVision: Value(
            supportsVision ??
                (sameType
                    ? existing?.supportsVision ?? defaults.supportsVision
                    : defaults.supportsVision),
          ),
          supportsJsonSchema: Value(
            supportsJsonSchema ??
                (sameType
                    ? existing?.supportsJsonSchema ??
                          defaults.supportsJsonSchema
                    : defaults.supportsJsonSchema),
          ),
          maxContextTokens: Value(normalizedContextTokens),
          cooldownUntilEpoch: Value(
            sameType ? existing?.cooldownUntilEpoch ?? 0 : 0,
          ),
          isEnabled: Value(existing?.isEnabled ?? true),
          createdAt: existing?.createdAt ?? DateTime.now(),
          isDefault: Value(makeDefault || (existing?.isDefault ?? false)),
        ),
      );
    } catch (_) {
      if (keyChanged) {
        if (previousKey != null && previousKey.isNotEmpty) {
          await store.writeProviderKey(configId, previousKey);
        } else {
          await store.deleteProviderKey(configId);
        }
      }
      rethrow;
    }

    await _dao.normalizePriorities();
    final all = await _dao.getAll();
    if (makeDefault || all.length == 1) {
      await setDefault(configId);
    }
    return configId;
  }

  Future<void> deleteProvider(String configId) async {
    final store = _ref.read(secureKeyStoreProvider);
    final previousKey = await store.readProviderKey(configId);
    await store.deleteProviderKey(configId);
    try {
      await _dao.deleteById(configId);
    } catch (_) {
      if (previousKey != null && previousKey.isNotEmpty) {
        await store.writeProviderKey(configId, previousKey);
      }
      rethrow;
    }
    await _dao.normalizePriorities();
    final remaining = await _dao.getAll();
    if (remaining.isNotEmpty && !remaining.any((config) => config.isDefault)) {
      await _dao.setDefault(remaining.first.id);
    }
  }

  Future<void> setDefault(String configId) async {
    final configs = await _dao.getAll();
    if (!configs.any((config) => config.id == configId)) return;
    final orderedIds = [
      configId,
      ...configs
          .where((config) => config.id != configId)
          .map((config) => config.id),
    ];
    await _dao.setOrder(orderedIds);
  }

  Future<void> moveProvider(int oldIndex, int targetIndex) async {
    final configs = await _dao.getAll();
    if (oldIndex < 0 || oldIndex >= configs.length) return;
    final target = targetIndex.clamp(0, configs.length - 1);
    final ids = configs.map((config) => config.id).toList();
    final moved = ids.removeAt(oldIndex);
    ids.insert(target, moved);
    await _dao.setOrder(ids);
  }

  Future<void> setEnabled(String configId, bool enabled) =>
      _dao.setEnabled(configId, enabled);

  Future<void> retryNow(String configId) => _dao.setCooldown(configId, 0);

  Future<String?> testSaved(String configId) async {
    final configs = await _dao.getAll();
    final config = configs.where((item) => item.id == configId).firstOrNull;
    if (config == null) {
      return 'This service is no longer available.';
    }
    final provider = await _ref
        .read(providerResolverProvider)
        .resolve(configId: configId, requireEnabled: false);
    if (provider == null) {
      return 'This service needs a valid address and key before it can be tested.';
    }
    final error = await const ProviderConnectionProbe().call(
      provider,
      model: config.defaultModel,
    );
    if (error == null) await _dao.setCooldown(configId, 0);
    return error;
  }

  /// Returns null on success, an error message on failure.
  Future<String?> testConnection(
    AIProvider provider, {
    required String model,
  }) => const ProviderConnectionProbe().call(provider, model: model);

  Future<List<String>> fetchModels(AIProvider provider) =>
      provider.listModels().timeout(providerDiscoveryTimeout);
}

final providerActionsProvider = Provider<ProviderActions>(
  (ref) => ProviderActions(ref),
);
