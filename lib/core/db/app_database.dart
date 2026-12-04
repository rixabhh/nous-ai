import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daos.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Conversations,
    Messages,
    Personas,
    McpServers,
    ProviderConfigs,
    AgentRuns,
    CompiledSkills,
    ExecutionTraces,
    SkillDedupCache,
    CommunityPackSync,
  ],
  daos: [
    ConversationsDao,
    MessagesDao,
    PersonasDao,
    McpServersDao,
    ProviderConfigsDao,
    AgentRunsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'nous'));

  /// In-memory constructor for tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _seedPersonas();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(compiledSkills);
        await migrator.createTable(executionTraces);
        await migrator.createTable(skillDedupCache);
        await migrator.createTable(communityPackSync);
        await migrator.addColumn(
          providerConfigs,
          providerConfigs.priorityOrder,
        );
        await migrator.addColumn(
          providerConfigs,
          providerConfigs.supportsVision,
        );
        await migrator.addColumn(
          providerConfigs,
          providerConfigs.supportsJsonSchema,
        );
        await migrator.addColumn(
          providerConfigs,
          providerConfigs.maxContextTokens,
        );
        await migrator.addColumn(
          providerConfigs,
          providerConfigs.cooldownUntilEpoch,
        );
        await migrator.addColumn(providerConfigs, providerConfigs.isEnabled);
      }
      if (from < 3) {
        await customStatement('''
          UPDATE provider_configs AS current
          SET priority_order = (
            SELECT COUNT(*)
            FROM provider_configs AS other
            WHERE other.created_at < current.created_at
               OR (other.created_at = current.created_at AND other.id < current.id)
          )
        ''');
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
    },
  );

  Future<void> _seedPersonas() async {
    final now = DateTime.now();
    await batch((batch) {
      batch.insertAll(personas, [
        PersonasCompanion.insert(
          id: 'persona_general',
          name: 'General Assistant',
          systemPrompt: const Value(
            'You are Nous, a precise, friendly AI assistant. '
            'Answer concisely and use markdown when it helps.',
          ),
          icon: const Value('sparkle'),
          isBuiltIn: const Value(true),
        ),
        PersonasCompanion.insert(
          id: 'persona_coding',
          name: 'Coding Agent',
          systemPrompt: const Value(
            'You are Nous, an expert software engineer. '
            'Write correct, idiomatic code with brief explanations. '
            'Prefer complete, runnable snippets.',
          ),
          icon: const Value('code'),
          isBuiltIn: const Value(true),
        ),
        PersonasCompanion.insert(
          id: 'persona_research',
          name: 'Research Agent',
          systemPrompt: const Value(
            'You are Nous, a thorough research assistant. '
            'Cite reasoning steps, compare options, and flag uncertainty.',
          ),
          icon: const Value('magnifyingGlass'),
          isBuiltIn: const Value(true),
        ),
      ]);
    });
    // ignore: avoid_print
    print('Seeded default personas at $now');
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
