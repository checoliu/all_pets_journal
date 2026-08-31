import 'package:drift/drift.dart';

import 'media_assets_table.dart';

@TableIndex(name: 'pets_owner_active_idx', columns: {#ownerId, #deletedAt})
@TableIndex(
  name: 'pets_operation_id_unique_idx',
  columns: {#operationId},
  unique: true,
)
@DataClassName('PetRow')
class Pets extends Table {
  TextColumn get id => text()();

  TextColumn get ownerId => text()();

  TextColumn get name => text().withLength(min: 1, max: 30)();

  TextColumn get species => text()();

  TextColumn get breedId => text().nullable()();

  TextColumn get breedDisplayName => text().nullable()();

  TextColumn get customBreedName => text().nullable()();

  TextColumn get sex => text()();

  DateTimeColumn get birthDate => dateTime().nullable()();

  DateTimeColumn get arrivalDate => dateTime().nullable()();

  RealColumn get weightValue => real().nullable()();

  TextColumn get weightUnit => text().nullable()();

  TextColumn get managementMode => text().nullable()();

  TextColumn get currentMetric => text().nullable()();

  TextColumn get notes => text().nullable()();

  TextColumn get speciesDetailsJson => text().nullable()();

  TextColumn get legalStatus => text().nullable()();

  IntColumn get avatarColorValue => integer()();

  TextColumn get avatarMediaId => text().nullable().references(
    MediaAssets,
    #id,
    onDelete: KeyAction.restrict,
  )();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  TextColumn get operationId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
