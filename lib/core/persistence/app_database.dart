import 'package:drift/drift.dart';

import 'database_connection.dart';
import 'database_constants.dart';
import 'tables/app_metadata_table.dart';
import 'tables/care_completions_table.dart';
import 'tables/care_tasks_table.dart';
import 'tables/media_assets_table.dart';
import 'tables/pet_records_table.dart';
import 'tables/pet_record_media_table.dart';
import 'tables/pets_table.dart';
import 'tables/reminders_table.dart';
import 'tables/user_preferences_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AppMetadataEntries,
    MediaAssets,
    Pets,
    UserPreferenceEntries,
    PetRecords,
    PetRecordMediaLinks,
    Reminders,
    CareTasks,
    CareCompletions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.defaults() : super(openAppDatabaseConnection());

  @override
  int get schemaVersion => appDatabaseSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        await runAppDatabaseMigration(
          database: this,
          migrator: migrator,
          from: from,
          to: to,
        );
      });
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      final now = DateTime.now().toUtc();
      await into(appMetadataEntries).insert(
        AppMetadataEntriesCompanion.insert(
          key: metadataDatabaseCreatedAt,
          value: now.toIso8601String(),
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
      await into(appMetadataEntries).insert(
        AppMetadataEntriesCompanion.insert(
          key: metadataSchemaSeedVersion,
          value: schemaSeedVersion.toString(),
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
      await into(appMetadataEntries).insert(
        AppMetadataEntriesCompanion.insert(
          key: metadataExampleDataImported,
          value: 'false',
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
      await into(appMetadataEntries).insert(
        AppMetadataEntriesCompanion.insert(
          key: metadataFirstLaunchCompleted,
          value: 'false',
          updatedAt: now,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    },
  );

  Future<void> verifyOpen() async {
    await customSelect('SELECT 1').getSingle();
  }
}

Future<void> runAppDatabaseMigration({
  required AppDatabase database,
  required Migrator migrator,
  required int from,
  required int to,
}) async {
  if (from > to) {
    throw StateError('不支持数据库降级：$from → $to');
  }

  if (from < 2 && to >= 2) {
    await migrator.createTable(database.petRecords);
    await migrator.createTable(database.reminders);
    await migrator.createTable(database.careTasks);
    await migrator.createTable(database.careCompletions);
    for (final statement in _v2IndexStatements) {
      await database.customStatement(statement);
    }
  }
  if (from < 3 && to >= 3) {
    if (!await _tableExists(database, 'media_assets')) {
      await migrator.createTable(database.mediaAssets);
    }
    if (!await _columnExists(database, 'pets', 'avatar_media_id')) {
      await migrator.addColumn(database.pets, database.pets.avatarMediaId);
    }
  }
  if (from < 4 && to >= 4) {
    await migrator.createTable(database.petRecordMediaLinks);
  }
}

Future<bool> _tableExists(AppDatabase database, String table) async {
  final row = await database
      .customSelect(
        'SELECT 1 AS present FROM sqlite_master '
        'WHERE type = ? AND name = ? LIMIT 1',
        variables: [Variable('table'), Variable(table)],
      )
      .getSingleOrNull();
  return row != null;
}

Future<bool> _columnExists(
  AppDatabase database,
  String table,
  String column,
) async {
  final rows = await database.customSelect('PRAGMA table_info($table)').get();
  return rows.any((row) => row.read<String>('name') == column);
}

const _v2IndexStatements = <String>[
  'CREATE INDEX IF NOT EXISTS pet_records_pet_timeline_idx ON pet_records (pet_id, deleted_at, occurred_at DESC, id DESC)',
  'CREATE INDEX IF NOT EXISTS pet_records_pet_type_history_idx ON pet_records (pet_id, record_type, deleted_at, occurred_at DESC)',
  'CREATE INDEX IF NOT EXISTS reminders_pet_schedule_idx ON reminders (pet_id, deleted_at, is_enabled, is_pinned DESC, is_important DESC, scheduled_at)',
  'CREATE UNIQUE INDEX IF NOT EXISTS care_tasks_reminder_occurrence_unique_idx ON care_tasks (source_reminder_id, scheduled_at)',
  'CREATE INDEX IF NOT EXISTS care_tasks_pet_status_schedule_idx ON care_tasks (pet_id, status, scheduled_at)',
  'CREATE INDEX IF NOT EXISTS care_tasks_status_due_idx ON care_tasks (status, due_at)',
  'CREATE INDEX IF NOT EXISTS care_tasks_pet_history_idx ON care_tasks (pet_id, status, resolved_at DESC)',
  'CREATE UNIQUE INDEX IF NOT EXISTS care_completions_task_unique_idx ON care_completions (task_id)',
  'CREATE UNIQUE INDEX IF NOT EXISTS care_completions_idempotency_unique_idx ON care_completions (idempotency_key)',
  'CREATE UNIQUE INDEX IF NOT EXISTS care_completions_linked_record_unique_idx ON care_completions (linked_record_id)',
  'CREATE INDEX IF NOT EXISTS care_completions_pet_history_idx ON care_completions (pet_id, completed_at DESC)',
];
