import 'package:drift/drift.dart';

/// Conversation threads shown in the sidebar.
class Conversations extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant('New chat'))();
  TextColumn get personaId => text().nullable()();
  TextColumn get providerId => text().nullable()();
  TextColumn get model => text().nullable()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();

  /// Set when this conversation branched from another one.
  TextColumn get branchedFromId => text().nullable()();

  /// `app` or `telegram` — used for the sidebar tag icon.
  TextColumn get source => text().withDefault(const Constant('app'))();

  /// JSON array of MCP server ids enabled for this conversation.
  TextColumn get mcpServerIds => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Individual chat messages.
class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId =>
      text().references(Conversations, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()(); // system|user|assistant|tool
  TextColumn get content => text().withDefault(const Constant(''))();
  TextColumn get toolCallsJson => text().nullable()();
  TextColumn get toolCallId => text().nullable()();
  TextColumn get toolName => text().nullable()();
  TextColumn get attachmentsJson => text().nullable()();
  IntColumn get promptTokens => integer().nullable()();
  IntColumn get completionTokens => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Agent personas / system prompts, switchable per conversation.
class Personas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get systemPrompt => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('robot'))();
  BoolColumn get isBuiltIn => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Saved MCP server connection configs.
class McpServers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// `streamableHttp` or `sse`.
  TextColumn get transport =>
      text().withDefault(const Constant('streamableHttp'))();
  TextColumn get url => text()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get lastStatus => text().withDefault(const Constant('idle'))();

  /// JSON object: toolName -> bool (true = confirm before running).
  TextColumn get toolConfirmations =>
      text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Non-secret AI provider configuration (keys live in secure storage).
class ProviderConfigs extends Table {
  TextColumn get id => text()();

  /// openai|anthropic|gemini|groq|openrouter|ollama|custom
  TextColumn get type => text()();
  TextColumn get name => text()();
  TextColumn get baseUrl => text().withDefault(const Constant(''))();
  TextColumn get defaultModel => text().withDefault(const Constant(''))();
  TextColumn get paramsJson => text().withDefault(const Constant('{}'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get hasKey => boolean().withDefault(const Constant(false))();
  IntColumn get priorityOrder => integer().withDefault(const Constant(0))();
  BoolColumn get supportsVision =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get supportsJsonSchema =>
      boolean().withDefault(const Constant(true))();
  IntColumn get maxContextTokens =>
      integer().withDefault(const Constant(32768))();
  IntColumn get cooldownUntilEpoch =>
      integer().withDefault(const Constant(0))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// User-approved deterministic workflows compiled from successful runs.
class CompiledSkills extends Table {
  TextColumn get skillId => text()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get source => text().withDefault(const Constant('LOCAL'))();
  TextColumn get targetPackage => text()();
  IntColumn get targetVersionCode => integer().nullable()();
  TextColumn get triggerExamplesJson => text()();
  TextColumn get parametersSchemaJson => text()();
  TextColumn get actionGraphJson => text()();
  TextColumn get webhookConfigJson => text().nullable()();
  RealColumn get avgLlmCalls => real().withDefault(const Constant(1.0))();
  IntColumn get executionCount => integer().withDefault(const Constant(0))();
  IntColumn get consecutiveFailures =>
      integer().withDefault(const Constant(0))();
  IntColumn get lastExecutedAt => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {skillId};
}

/// Pruned exploratory trajectories used to detect repeatable workflows.
class ExecutionTraces extends Table {
  TextColumn get traceId => text()();
  TextColumn get normalizedIntent => text()();
  TextColumn get intentFingerprint => text()();
  TextColumn get primaryPackage => text()();
  IntColumn get appVersionCode => integer().nullable()();
  TextColumn get stepsJson => text()();
  IntColumn get llmCallsUsed => integer()();
  TextColumn get status => text()();
  TextColumn get compiledSkillId => text().nullable()();
  BoolColumn get uploadedAnonymously =>
      boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {traceId};
}

/// Per-skill keys already handled by deterministic workflows.
class SkillDedupCache extends Table {
  TextColumn get skillId => text()();
  TextColumn get itemKey => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {skillId, itemKey};
}

/// Verified local manifest state for community workflow packages.
class CommunityPackSync extends Table {
  TextColumn get packageName => text()();
  IntColumn get appVersionCode => integer()();
  TextColumn get etag => text()();
  BoolColumn get signatureVerified =>
      boolean().withDefault(const Constant(true))();
  IntColumn get syncedAt => integer()();

  @override
  Set<Column> get primaryKey => {packageName};
}

/// Persisted agent runs (tool-call timelines) for the Run Viewer.
class AgentRuns extends Table {
  TextColumn get id => text()();
  TextColumn get conversationId => text()();
  TextColumn get triggerMessageId => text().nullable()();
  TextColumn get status => text().withDefault(
    const Constant('running'),
  )(); // running|done|error|cancelled
  TextColumn get stepsJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
