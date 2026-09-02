// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/database_constants.dart';
import 'package:all_pets_journal/core/persistence/repositories/app_metadata_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

const _now = 1738312215000;

void main() {
  test('真实 v2 文件迁移到当前 v4 后保留全部 D2 数据和偏好', () async {
    final directory = await Directory.systemTemp.createTemp('all-pets-v2-v4-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/migration.sqlite');
    _createV2Fixture(file);

    final database = AppDatabase(NativeDatabase(file));
    addTearDown(database.close);
    await database.verifyOpen();

    expect(database.schemaVersion, 4);
    expect(
      (await database.customSelect('PRAGMA user_version').getSingle())
          .read<int>('user_version'),
      4,
    );
    expect(await _count(database, 'pets'), 1);
    expect(await _count(database, 'pet_records'), 1);
    expect(await _count(database, 'reminders'), 1);
    expect(await _count(database, 'care_tasks'), 1);
    expect(await _count(database, 'care_completions'), 1);
    expect(await _count(database, 'media_assets'), 0);
    expect(await _count(database, 'pet_record_media'), 0);
    final pet = await database.select(database.pets).getSingle();
    expect(pet.id, 'pet-v2');
    expect(pet.avatarMediaId, isNull);
    final preferences = await database
        .select(database.userPreferenceEntries)
        .getSingle();
    expect(preferences.currentPetId, 'pet-v2');
    expect(preferences.weightUnitPreference, 'g');
    expect(
      await AppMetadataRepository(database).getValue(metadataLocalActorId),
      '11111111-1111-4111-8111-111111111111',
    );
    expect(await _value(database, 'pet_records', 'title'), '早餐');
    expect(await _value(database, 'reminders', 'title'), '早餐提醒');
    expect(await _value(database, 'care_tasks', 'status'), 'completed');
    expect(await _value(database, 'care_completions', 'note'), '吃完了');
  });
}

void _createV2Fixture(File file) {
  final database = sqlite.sqlite3.open(file.path);
  try {
    database.execute('PRAGMA foreign_keys = ON');
    for (final statement in _v2Tables) {
      database.execute(statement);
    }
    database.execute('PRAGMA user_version = 2');
    database.execute(
      'INSERT INTO app_metadata (key, value, updated_at) VALUES (?, ?, ?)',
      [metadataLocalActorId, '11111111-1111-4111-8111-111111111111', _now],
    );
    database.execute(
      'INSERT INTO pets (id, owner_id, name, species, sex, management_mode, current_metric, avatar_color_value, created_at, updated_at, operation_id) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        'pet-v2',
        'user-demo',
        '小福',
        'cat',
        'unknown',
        'individual',
        '4.2 kg',
        0xffffead8,
        _now,
        _now,
        'pet-v2-create',
      ],
    );
    database.execute(
      'INSERT INTO user_preferences (id, current_pet_id, weight_unit_preference, in_app_reminders_enabled, gentle_motion_enabled, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
      ['singleton', 'pet-v2', 'g', 1, 1, _now, _now],
    );
    database.execute(
      'INSERT INTO pet_records (id, pet_id, record_type, title, content, occurred_at, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      ['record-v2', 'pet-v2', 'feeding', '早餐', '主食罐', _now, _now, _now],
    );
    database.execute(
      'INSERT INTO reminders (id, pet_id, reminder_type, title, scheduled_at, repeat_kind, is_enabled, is_pinned, is_important, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        'reminder-v2',
        'pet-v2',
        'feeding',
        '早餐提醒',
        _now,
        'daily',
        1,
        0,
        0,
        _now,
        _now,
      ],
    );
    database.execute(
      'INSERT INTO care_tasks (id, pet_id, task_type, title, scheduled_at, due_at, repeat_kind, status, priority, source_reminder_id, generated_record_type, resolved_by_local_actor_id, resolved_at, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        'task-v2',
        'pet-v2',
        'feeding',
        '早餐',
        _now,
        _now + 3600000000,
        'daily',
        'completed',
        'normal',
        'reminder-v2',
        'feeding',
        '11111111-1111-4111-8111-111111111111',
        _now,
        _now,
        _now,
      ],
    );
    database.execute(
      'INSERT INTO care_completions (id, task_id, pet_id, completed_by_local_actor_id, completed_at, note, linked_record_id, idempotency_key, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        'completion-v2',
        'task-v2',
        'pet-v2',
        '11111111-1111-4111-8111-111111111111',
        _now,
        '吃完了',
        'record-v2',
        'complete-v2',
        _now,
      ],
    );
  } finally {
    database.close();
  }
}

Future<int> _count(AppDatabase database, String table) async =>
    (await database
            .customSelect('SELECT COUNT(*) AS value FROM $table')
            .getSingle())
        .read<int>('value');

Future<String?> _value(
  AppDatabase database,
  String table,
  String column,
) async =>
    (await database
            .customSelect('SELECT $column AS value FROM $table')
            .getSingle())
        .read<String?>('value');

const _v2Tables = <String>[
  '''CREATE TABLE app_metadata (
    key TEXT NOT NULL PRIMARY KEY,
    value TEXT NOT NULL,
    updated_at INTEGER NOT NULL
  )''',
  '''CREATE TABLE pets (
    id TEXT NOT NULL PRIMARY KEY,
    owner_id TEXT NOT NULL,
    name TEXT NOT NULL,
    species TEXT NOT NULL,
    breed_id TEXT,
    breed_display_name TEXT,
    custom_breed_name TEXT,
    sex TEXT NOT NULL,
    birth_date INTEGER,
    arrival_date INTEGER,
    weight_value REAL,
    weight_unit TEXT,
    management_mode TEXT,
    current_metric TEXT,
    notes TEXT,
    species_details_json TEXT,
    legal_status TEXT,
    avatar_color_value INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER,
    operation_id TEXT
  )''',
  '''CREATE TABLE user_preferences (
    id TEXT NOT NULL PRIMARY KEY,
    current_pet_id TEXT REFERENCES pets(id) ON DELETE SET NULL,
    weight_unit_preference TEXT NOT NULL,
    in_app_reminders_enabled INTEGER NOT NULL,
    gentle_motion_enabled INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
  )''',
  '''CREATE TABLE pet_records (
    id TEXT NOT NULL PRIMARY KEY,
    pet_id TEXT NOT NULL REFERENCES pets(id) ON DELETE RESTRICT,
    record_type TEXT NOT NULL,
    title TEXT NOT NULL,
    content TEXT,
    custom_type_name TEXT,
    value_label TEXT,
    weight_value REAL,
    weight_unit TEXT,
    occurred_at INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER,
    UNIQUE(id, pet_id)
  )''',
  '''CREATE TABLE reminders (
    id TEXT NOT NULL PRIMARY KEY,
    pet_id TEXT NOT NULL REFERENCES pets(id) ON DELETE RESTRICT,
    reminder_type TEXT NOT NULL,
    title TEXT NOT NULL,
    scheduled_at INTEGER NOT NULL,
    repeat_kind TEXT NOT NULL,
    repeat_interval_days INTEGER,
    repeat_weekdays_mask INTEGER,
    repeat_month_day INTEGER,
    is_enabled INTEGER NOT NULL,
    is_pinned INTEGER NOT NULL,
    is_important INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    deleted_at INTEGER,
    UNIQUE(id, pet_id)
  )''',
  '''CREATE TABLE care_tasks (
    id TEXT NOT NULL PRIMARY KEY,
    pet_id TEXT NOT NULL REFERENCES pets(id) ON DELETE RESTRICT,
    task_type TEXT NOT NULL,
    title TEXT NOT NULL,
    scheduled_at INTEGER NOT NULL,
    due_at INTEGER,
    repeat_kind TEXT NOT NULL,
    repeat_interval_days INTEGER,
    repeat_weekdays_mask INTEGER,
    repeat_month_day INTEGER,
    status TEXT NOT NULL,
    priority TEXT NOT NULL,
    source_reminder_id TEXT,
    generated_record_type TEXT,
    skip_reason TEXT,
    resolved_by_local_actor_id TEXT,
    resolved_at INTEGER,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    UNIQUE(id, pet_id),
    FOREIGN KEY(source_reminder_id, pet_id) REFERENCES reminders(id, pet_id) ON DELETE RESTRICT
  )''',
  '''CREATE TABLE care_completions (
    id TEXT NOT NULL PRIMARY KEY,
    task_id TEXT NOT NULL,
    pet_id TEXT NOT NULL REFERENCES pets(id) ON DELETE RESTRICT,
    completed_by_local_actor_id TEXT NOT NULL,
    completed_at INTEGER NOT NULL,
    note TEXT,
    linked_record_id TEXT,
    override_reason TEXT,
    idempotency_key TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    FOREIGN KEY(task_id, pet_id) REFERENCES care_tasks(id, pet_id) ON DELETE RESTRICT,
    FOREIGN KEY(linked_record_id, pet_id) REFERENCES pet_records(id, pet_id) ON DELETE RESTRICT
  )''',
];
