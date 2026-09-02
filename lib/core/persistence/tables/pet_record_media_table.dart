import 'package:drift/drift.dart';

import 'media_assets_table.dart';
import 'pet_records_table.dart';

@TableIndex(
  name: 'pet_record_media_record_order_unique_idx',
  columns: {#recordId, #sortOrder},
  unique: true,
)
@TableIndex(
  name: 'pet_record_media_media_reference_idx',
  columns: {#mediaAssetId},
)
@DataClassName('PetRecordMediaRow')
class PetRecordMediaLinks extends Table {
  TextColumn get recordId =>
      text().references(PetRecords, #id, onDelete: KeyAction.restrict)();

  TextColumn get mediaAssetId =>
      text().references(MediaAssets, #id, onDelete: KeyAction.restrict)();

  IntColumn get sortOrder => integer()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {recordId, mediaAssetId};

  @override
  String get tableName => 'pet_record_media';

  @override
  List<String> get customConstraints => ['CHECK (sort_order BETWEEN 0 AND 8)'];
}
