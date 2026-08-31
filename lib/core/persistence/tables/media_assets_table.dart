import 'package:drift/drift.dart';

@TableIndex(
  name: 'media_assets_local_storage_key_unique_idx',
  columns: {#localStorageKey},
  unique: true,
)
@DataClassName('MediaAssetRow')
class MediaAssets extends Table {
  TextColumn get id => text()();

  TextColumn get mediaType =>
      text().customConstraint("NOT NULL CHECK (media_type = 'image')")();

  TextColumn get localStorageKey => text()();

  TextColumn get mimeType => text().nullable()();

  IntColumn get width => integer().nullable()();

  IntColumn get height => integer().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (length(local_storage_key) BETWEEN 1 AND 240)',
    'CHECK (width IS NULL OR width > 0)',
    'CHECK (height IS NULL OR height > 0)',
  ];
}
