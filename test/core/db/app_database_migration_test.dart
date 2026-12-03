import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nous/core/db/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates version 1 data and creates workflow storage', () async {
    final directory = await Directory.systemTemp.createTemp('nous_db_test_');
    final file = File('${directory.path}/nous.sqlite');
    addTearDown(() => directory.delete(recursive: true));

    var database = AppDatabase.forTesting(NativeDatabase(file));
    await database
        .into(database.conversations)
        .insert(
          ConversationsCompanion.insert(
            id: 'existing-conversation',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        );

    for (final table in [
      'compiled_skills',
      'execution_traces',
      'skill_dedup_cache',
      'community_pack_sync',
    ]) {
      await database.customStatement('DROP TABLE $table');
    }
    for (final column in [
      'priority_order',
      'supports_vision',
      'supports_json_schema',
      'max_context_tokens',
      'cooldown_until_epoch',
      'is_enabled',
    ]) {
      await database.customStatement(
        'ALTER TABLE provider_configs DROP COLUMN $column',
      );
    }
    await database.customStatement('PRAGMA user_version = 1');
    await database.close();

    database = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(database.close);

    expect(
      (await database.conversationsDao.getById('existing-conversation'))?.id,
      'existing-conversation',
    );
    final tableRows = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('compiled_skills', 'execution_traces', 'skill_dedup_cache', "
          "'community_pack_sync')",
        )
        .get();
    expect(tableRows.map((row) => row.read<String>('name')).toSet(), {
      'compiled_skills',
      'execution_traces',
      'skill_dedup_cache',
      'community_pack_sync',
    });
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      2,
    );
    expect(
      (await database.customSelect('PRAGMA journal_mode').getSingle())
          .read<String>('journal_mode'),
      'wal',
    );
  });

  test('enforces the skill deduplication composite key', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final row = SkillDedupCacheCompanion.insert(
      skillId: 'skill-1',
      itemKey: 'item-1',
      createdAt: 1,
    );

    await database.into(database.skillDedupCache).insert(row);

    expect(
      database.into(database.skillDedupCache).insert(row),
      throwsA(isA<SqliteException>()),
    );
  });
}
