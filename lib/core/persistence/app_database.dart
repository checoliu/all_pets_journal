import 'package:drift/drift.dart';

import 'database_connection.dart';
import 'database_constants.dart';
import 'tables/app_metadata_table.dart';
import 'tables/pets_table.dart';
import 'tables/user_preferences_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [AppMetadataEntries, Pets, UserPreferenceEntries])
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
        await runAppDatabaseMigration(migrator: migrator, from: from, to: to);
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
  required Migrator migrator,
  required int from,
  required int to,
}) async {
  if (from > to) {
    throw StateError('不支持数据库降级：$from → $to');
  }

  // schema v1 是首个持久化版本。未来 v1 → v2 迁移集中添加在此处，
  // 不允许分散到 Repository 或页面。
}
