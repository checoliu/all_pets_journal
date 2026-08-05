// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetadataEntriesTable extends AppMetadataEntries
    with TableInfo<$AppMetadataEntriesTable, AppMetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetadataEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetadataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetadataRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppMetadataEntriesTable createAlias(String alias) {
    return $AppMetadataEntriesTable(attachedDatabase, alias);
  }
}

class AppMetadataRow extends DataClass implements Insertable<AppMetadataRow> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const AppMetadataRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppMetadataEntriesCompanion toCompanion(bool nullToAbsent) {
    return AppMetadataEntriesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppMetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetadataRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppMetadataRow copyWith({String? key, String? value, DateTime? updatedAt}) =>
      AppMetadataRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppMetadataRow copyWithCompanion(AppMetadataEntriesCompanion data) {
    return AppMetadataRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetadataRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppMetadataEntriesCompanion extends UpdateCompanion<AppMetadataRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppMetadataEntriesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetadataEntriesCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppMetadataRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetadataEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppMetadataEntriesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetadataEntriesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PetsTable extends Pets with TableInfo<$PetsTable, PetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speciesMeta = const VerificationMeta(
    'species',
  );
  @override
  late final GeneratedColumn<String> species = GeneratedColumn<String>(
    'species',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _breedIdMeta = const VerificationMeta(
    'breedId',
  );
  @override
  late final GeneratedColumn<String> breedId = GeneratedColumn<String>(
    'breed_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _breedDisplayNameMeta = const VerificationMeta(
    'breedDisplayName',
  );
  @override
  late final GeneratedColumn<String> breedDisplayName = GeneratedColumn<String>(
    'breed_display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customBreedNameMeta = const VerificationMeta(
    'customBreedName',
  );
  @override
  late final GeneratedColumn<String> customBreedName = GeneratedColumn<String>(
    'custom_breed_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arrivalDateMeta = const VerificationMeta(
    'arrivalDate',
  );
  @override
  late final GeneratedColumn<DateTime> arrivalDate = GeneratedColumn<DateTime>(
    'arrival_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightValueMeta = const VerificationMeta(
    'weightValue',
  );
  @override
  late final GeneratedColumn<double> weightValue = GeneratedColumn<double>(
    'weight_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _managementModeMeta = const VerificationMeta(
    'managementMode',
  );
  @override
  late final GeneratedColumn<String> managementMode = GeneratedColumn<String>(
    'management_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentMetricMeta = const VerificationMeta(
    'currentMetric',
  );
  @override
  late final GeneratedColumn<String> currentMetric = GeneratedColumn<String>(
    'current_metric',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _speciesDetailsJsonMeta =
      const VerificationMeta('speciesDetailsJson');
  @override
  late final GeneratedColumn<String> speciesDetailsJson =
      GeneratedColumn<String>(
        'species_details_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _legalStatusMeta = const VerificationMeta(
    'legalStatus',
  );
  @override
  late final GeneratedColumn<String> legalStatus = GeneratedColumn<String>(
    'legal_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarColorValueMeta = const VerificationMeta(
    'avatarColorValue',
  );
  @override
  late final GeneratedColumn<int> avatarColorValue = GeneratedColumn<int>(
    'avatar_color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    name,
    species,
    breedId,
    breedDisplayName,
    customBreedName,
    sex,
    birthDate,
    arrivalDate,
    weightValue,
    weightUnit,
    managementMode,
    currentMetric,
    notes,
    speciesDetailsJson,
    legalStatus,
    avatarColorValue,
    createdAt,
    updatedAt,
    deletedAt,
    operationId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pets';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('species')) {
      context.handle(
        _speciesMeta,
        species.isAcceptableOrUnknown(data['species']!, _speciesMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesMeta);
    }
    if (data.containsKey('breed_id')) {
      context.handle(
        _breedIdMeta,
        breedId.isAcceptableOrUnknown(data['breed_id']!, _breedIdMeta),
      );
    }
    if (data.containsKey('breed_display_name')) {
      context.handle(
        _breedDisplayNameMeta,
        breedDisplayName.isAcceptableOrUnknown(
          data['breed_display_name']!,
          _breedDisplayNameMeta,
        ),
      );
    }
    if (data.containsKey('custom_breed_name')) {
      context.handle(
        _customBreedNameMeta,
        customBreedName.isAcceptableOrUnknown(
          data['custom_breed_name']!,
          _customBreedNameMeta,
        ),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    }
    if (data.containsKey('arrival_date')) {
      context.handle(
        _arrivalDateMeta,
        arrivalDate.isAcceptableOrUnknown(
          data['arrival_date']!,
          _arrivalDateMeta,
        ),
      );
    }
    if (data.containsKey('weight_value')) {
      context.handle(
        _weightValueMeta,
        weightValue.isAcceptableOrUnknown(
          data['weight_value']!,
          _weightValueMeta,
        ),
      );
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('management_mode')) {
      context.handle(
        _managementModeMeta,
        managementMode.isAcceptableOrUnknown(
          data['management_mode']!,
          _managementModeMeta,
        ),
      );
    }
    if (data.containsKey('current_metric')) {
      context.handle(
        _currentMetricMeta,
        currentMetric.isAcceptableOrUnknown(
          data['current_metric']!,
          _currentMetricMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('species_details_json')) {
      context.handle(
        _speciesDetailsJsonMeta,
        speciesDetailsJson.isAcceptableOrUnknown(
          data['species_details_json']!,
          _speciesDetailsJsonMeta,
        ),
      );
    }
    if (data.containsKey('legal_status')) {
      context.handle(
        _legalStatusMeta,
        legalStatus.isAcceptableOrUnknown(
          data['legal_status']!,
          _legalStatusMeta,
        ),
      );
    }
    if (data.containsKey('avatar_color_value')) {
      context.handle(
        _avatarColorValueMeta,
        avatarColorValue.isAcceptableOrUnknown(
          data['avatar_color_value']!,
          _avatarColorValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_avatarColorValueMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      species: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species'],
      )!,
      breedId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_id'],
      ),
      breedDisplayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}breed_display_name'],
      ),
      customBreedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_breed_name'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}birth_date'],
      ),
      arrivalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arrival_date'],
      ),
      weightValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_value'],
      ),
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      ),
      managementMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}management_mode'],
      ),
      currentMetric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_metric'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      speciesDetailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_details_json'],
      ),
      legalStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}legal_status'],
      ),
      avatarColorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avatar_color_value'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      ),
    );
  }

  @override
  $PetsTable createAlias(String alias) {
    return $PetsTable(attachedDatabase, alias);
  }
}

class PetRow extends DataClass implements Insertable<PetRow> {
  final String id;
  final String ownerId;
  final String name;
  final String species;
  final String? breedId;
  final String? breedDisplayName;
  final String? customBreedName;
  final String sex;
  final DateTime? birthDate;
  final DateTime? arrivalDate;
  final double? weightValue;
  final String? weightUnit;
  final String? managementMode;
  final String? currentMetric;
  final String? notes;
  final String? speciesDetailsJson;
  final String? legalStatus;
  final int avatarColorValue;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String? operationId;
  const PetRow({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.species,
    this.breedId,
    this.breedDisplayName,
    this.customBreedName,
    required this.sex,
    this.birthDate,
    this.arrivalDate,
    this.weightValue,
    this.weightUnit,
    this.managementMode,
    this.currentMetric,
    this.notes,
    this.speciesDetailsJson,
    this.legalStatus,
    required this.avatarColorValue,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.operationId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['name'] = Variable<String>(name);
    map['species'] = Variable<String>(species);
    if (!nullToAbsent || breedId != null) {
      map['breed_id'] = Variable<String>(breedId);
    }
    if (!nullToAbsent || breedDisplayName != null) {
      map['breed_display_name'] = Variable<String>(breedDisplayName);
    }
    if (!nullToAbsent || customBreedName != null) {
      map['custom_breed_name'] = Variable<String>(customBreedName);
    }
    map['sex'] = Variable<String>(sex);
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<DateTime>(birthDate);
    }
    if (!nullToAbsent || arrivalDate != null) {
      map['arrival_date'] = Variable<DateTime>(arrivalDate);
    }
    if (!nullToAbsent || weightValue != null) {
      map['weight_value'] = Variable<double>(weightValue);
    }
    if (!nullToAbsent || weightUnit != null) {
      map['weight_unit'] = Variable<String>(weightUnit);
    }
    if (!nullToAbsent || managementMode != null) {
      map['management_mode'] = Variable<String>(managementMode);
    }
    if (!nullToAbsent || currentMetric != null) {
      map['current_metric'] = Variable<String>(currentMetric);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || speciesDetailsJson != null) {
      map['species_details_json'] = Variable<String>(speciesDetailsJson);
    }
    if (!nullToAbsent || legalStatus != null) {
      map['legal_status'] = Variable<String>(legalStatus);
    }
    map['avatar_color_value'] = Variable<int>(avatarColorValue);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || operationId != null) {
      map['operation_id'] = Variable<String>(operationId);
    }
    return map;
  }

  PetsCompanion toCompanion(bool nullToAbsent) {
    return PetsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      name: Value(name),
      species: Value(species),
      breedId: breedId == null && nullToAbsent
          ? const Value.absent()
          : Value(breedId),
      breedDisplayName: breedDisplayName == null && nullToAbsent
          ? const Value.absent()
          : Value(breedDisplayName),
      customBreedName: customBreedName == null && nullToAbsent
          ? const Value.absent()
          : Value(customBreedName),
      sex: Value(sex),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      arrivalDate: arrivalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(arrivalDate),
      weightValue: weightValue == null && nullToAbsent
          ? const Value.absent()
          : Value(weightValue),
      weightUnit: weightUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(weightUnit),
      managementMode: managementMode == null && nullToAbsent
          ? const Value.absent()
          : Value(managementMode),
      currentMetric: currentMetric == null && nullToAbsent
          ? const Value.absent()
          : Value(currentMetric),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      speciesDetailsJson: speciesDetailsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(speciesDetailsJson),
      legalStatus: legalStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(legalStatus),
      avatarColorValue: Value(avatarColorValue),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      operationId: operationId == null && nullToAbsent
          ? const Value.absent()
          : Value(operationId),
    );
  }

  factory PetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      name: serializer.fromJson<String>(json['name']),
      species: serializer.fromJson<String>(json['species']),
      breedId: serializer.fromJson<String?>(json['breedId']),
      breedDisplayName: serializer.fromJson<String?>(json['breedDisplayName']),
      customBreedName: serializer.fromJson<String?>(json['customBreedName']),
      sex: serializer.fromJson<String>(json['sex']),
      birthDate: serializer.fromJson<DateTime?>(json['birthDate']),
      arrivalDate: serializer.fromJson<DateTime?>(json['arrivalDate']),
      weightValue: serializer.fromJson<double?>(json['weightValue']),
      weightUnit: serializer.fromJson<String?>(json['weightUnit']),
      managementMode: serializer.fromJson<String?>(json['managementMode']),
      currentMetric: serializer.fromJson<String?>(json['currentMetric']),
      notes: serializer.fromJson<String?>(json['notes']),
      speciesDetailsJson: serializer.fromJson<String?>(
        json['speciesDetailsJson'],
      ),
      legalStatus: serializer.fromJson<String?>(json['legalStatus']),
      avatarColorValue: serializer.fromJson<int>(json['avatarColorValue']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      operationId: serializer.fromJson<String?>(json['operationId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'name': serializer.toJson<String>(name),
      'species': serializer.toJson<String>(species),
      'breedId': serializer.toJson<String?>(breedId),
      'breedDisplayName': serializer.toJson<String?>(breedDisplayName),
      'customBreedName': serializer.toJson<String?>(customBreedName),
      'sex': serializer.toJson<String>(sex),
      'birthDate': serializer.toJson<DateTime?>(birthDate),
      'arrivalDate': serializer.toJson<DateTime?>(arrivalDate),
      'weightValue': serializer.toJson<double?>(weightValue),
      'weightUnit': serializer.toJson<String?>(weightUnit),
      'managementMode': serializer.toJson<String?>(managementMode),
      'currentMetric': serializer.toJson<String?>(currentMetric),
      'notes': serializer.toJson<String?>(notes),
      'speciesDetailsJson': serializer.toJson<String?>(speciesDetailsJson),
      'legalStatus': serializer.toJson<String?>(legalStatus),
      'avatarColorValue': serializer.toJson<int>(avatarColorValue),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'operationId': serializer.toJson<String?>(operationId),
    };
  }

  PetRow copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? species,
    Value<String?> breedId = const Value.absent(),
    Value<String?> breedDisplayName = const Value.absent(),
    Value<String?> customBreedName = const Value.absent(),
    String? sex,
    Value<DateTime?> birthDate = const Value.absent(),
    Value<DateTime?> arrivalDate = const Value.absent(),
    Value<double?> weightValue = const Value.absent(),
    Value<String?> weightUnit = const Value.absent(),
    Value<String?> managementMode = const Value.absent(),
    Value<String?> currentMetric = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> speciesDetailsJson = const Value.absent(),
    Value<String?> legalStatus = const Value.absent(),
    int? avatarColorValue,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> operationId = const Value.absent(),
  }) => PetRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    name: name ?? this.name,
    species: species ?? this.species,
    breedId: breedId.present ? breedId.value : this.breedId,
    breedDisplayName: breedDisplayName.present
        ? breedDisplayName.value
        : this.breedDisplayName,
    customBreedName: customBreedName.present
        ? customBreedName.value
        : this.customBreedName,
    sex: sex ?? this.sex,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    arrivalDate: arrivalDate.present ? arrivalDate.value : this.arrivalDate,
    weightValue: weightValue.present ? weightValue.value : this.weightValue,
    weightUnit: weightUnit.present ? weightUnit.value : this.weightUnit,
    managementMode: managementMode.present
        ? managementMode.value
        : this.managementMode,
    currentMetric: currentMetric.present
        ? currentMetric.value
        : this.currentMetric,
    notes: notes.present ? notes.value : this.notes,
    speciesDetailsJson: speciesDetailsJson.present
        ? speciesDetailsJson.value
        : this.speciesDetailsJson,
    legalStatus: legalStatus.present ? legalStatus.value : this.legalStatus,
    avatarColorValue: avatarColorValue ?? this.avatarColorValue,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    operationId: operationId.present ? operationId.value : this.operationId,
  );
  PetRow copyWithCompanion(PetsCompanion data) {
    return PetRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      name: data.name.present ? data.name.value : this.name,
      species: data.species.present ? data.species.value : this.species,
      breedId: data.breedId.present ? data.breedId.value : this.breedId,
      breedDisplayName: data.breedDisplayName.present
          ? data.breedDisplayName.value
          : this.breedDisplayName,
      customBreedName: data.customBreedName.present
          ? data.customBreedName.value
          : this.customBreedName,
      sex: data.sex.present ? data.sex.value : this.sex,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      arrivalDate: data.arrivalDate.present
          ? data.arrivalDate.value
          : this.arrivalDate,
      weightValue: data.weightValue.present
          ? data.weightValue.value
          : this.weightValue,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      managementMode: data.managementMode.present
          ? data.managementMode.value
          : this.managementMode,
      currentMetric: data.currentMetric.present
          ? data.currentMetric.value
          : this.currentMetric,
      notes: data.notes.present ? data.notes.value : this.notes,
      speciesDetailsJson: data.speciesDetailsJson.present
          ? data.speciesDetailsJson.value
          : this.speciesDetailsJson,
      legalStatus: data.legalStatus.present
          ? data.legalStatus.value
          : this.legalStatus,
      avatarColorValue: data.avatarColorValue.present
          ? data.avatarColorValue.value
          : this.avatarColorValue,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breedId: $breedId, ')
          ..write('breedDisplayName: $breedDisplayName, ')
          ..write('customBreedName: $customBreedName, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('arrivalDate: $arrivalDate, ')
          ..write('weightValue: $weightValue, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('managementMode: $managementMode, ')
          ..write('currentMetric: $currentMetric, ')
          ..write('notes: $notes, ')
          ..write('speciesDetailsJson: $speciesDetailsJson, ')
          ..write('legalStatus: $legalStatus, ')
          ..write('avatarColorValue: $avatarColorValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('operationId: $operationId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerId,
    name,
    species,
    breedId,
    breedDisplayName,
    customBreedName,
    sex,
    birthDate,
    arrivalDate,
    weightValue,
    weightUnit,
    managementMode,
    currentMetric,
    notes,
    speciesDetailsJson,
    legalStatus,
    avatarColorValue,
    createdAt,
    updatedAt,
    deletedAt,
    operationId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.name == this.name &&
          other.species == this.species &&
          other.breedId == this.breedId &&
          other.breedDisplayName == this.breedDisplayName &&
          other.customBreedName == this.customBreedName &&
          other.sex == this.sex &&
          other.birthDate == this.birthDate &&
          other.arrivalDate == this.arrivalDate &&
          other.weightValue == this.weightValue &&
          other.weightUnit == this.weightUnit &&
          other.managementMode == this.managementMode &&
          other.currentMetric == this.currentMetric &&
          other.notes == this.notes &&
          other.speciesDetailsJson == this.speciesDetailsJson &&
          other.legalStatus == this.legalStatus &&
          other.avatarColorValue == this.avatarColorValue &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.operationId == this.operationId);
}

class PetsCompanion extends UpdateCompanion<PetRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> name;
  final Value<String> species;
  final Value<String?> breedId;
  final Value<String?> breedDisplayName;
  final Value<String?> customBreedName;
  final Value<String> sex;
  final Value<DateTime?> birthDate;
  final Value<DateTime?> arrivalDate;
  final Value<double?> weightValue;
  final Value<String?> weightUnit;
  final Value<String?> managementMode;
  final Value<String?> currentMetric;
  final Value<String?> notes;
  final Value<String?> speciesDetailsJson;
  final Value<String?> legalStatus;
  final Value<int> avatarColorValue;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> operationId;
  final Value<int> rowid;
  const PetsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.name = const Value.absent(),
    this.species = const Value.absent(),
    this.breedId = const Value.absent(),
    this.breedDisplayName = const Value.absent(),
    this.customBreedName = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.arrivalDate = const Value.absent(),
    this.weightValue = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.managementMode = const Value.absent(),
    this.currentMetric = const Value.absent(),
    this.notes = const Value.absent(),
    this.speciesDetailsJson = const Value.absent(),
    this.legalStatus = const Value.absent(),
    this.avatarColorValue = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.operationId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PetsCompanion.insert({
    required String id,
    required String ownerId,
    required String name,
    required String species,
    this.breedId = const Value.absent(),
    this.breedDisplayName = const Value.absent(),
    this.customBreedName = const Value.absent(),
    required String sex,
    this.birthDate = const Value.absent(),
    this.arrivalDate = const Value.absent(),
    this.weightValue = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.managementMode = const Value.absent(),
    this.currentMetric = const Value.absent(),
    this.notes = const Value.absent(),
    this.speciesDetailsJson = const Value.absent(),
    this.legalStatus = const Value.absent(),
    required int avatarColorValue,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.operationId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       name = Value(name),
       species = Value(species),
       sex = Value(sex),
       avatarColorValue = Value(avatarColorValue),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PetRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? name,
    Expression<String>? species,
    Expression<String>? breedId,
    Expression<String>? breedDisplayName,
    Expression<String>? customBreedName,
    Expression<String>? sex,
    Expression<DateTime>? birthDate,
    Expression<DateTime>? arrivalDate,
    Expression<double>? weightValue,
    Expression<String>? weightUnit,
    Expression<String>? managementMode,
    Expression<String>? currentMetric,
    Expression<String>? notes,
    Expression<String>? speciesDetailsJson,
    Expression<String>? legalStatus,
    Expression<int>? avatarColorValue,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? operationId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (name != null) 'name': name,
      if (species != null) 'species': species,
      if (breedId != null) 'breed_id': breedId,
      if (breedDisplayName != null) 'breed_display_name': breedDisplayName,
      if (customBreedName != null) 'custom_breed_name': customBreedName,
      if (sex != null) 'sex': sex,
      if (birthDate != null) 'birth_date': birthDate,
      if (arrivalDate != null) 'arrival_date': arrivalDate,
      if (weightValue != null) 'weight_value': weightValue,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (managementMode != null) 'management_mode': managementMode,
      if (currentMetric != null) 'current_metric': currentMetric,
      if (notes != null) 'notes': notes,
      if (speciesDetailsJson != null)
        'species_details_json': speciesDetailsJson,
      if (legalStatus != null) 'legal_status': legalStatus,
      if (avatarColorValue != null) 'avatar_color_value': avatarColorValue,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (operationId != null) 'operation_id': operationId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PetsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? name,
    Value<String>? species,
    Value<String?>? breedId,
    Value<String?>? breedDisplayName,
    Value<String?>? customBreedName,
    Value<String>? sex,
    Value<DateTime?>? birthDate,
    Value<DateTime?>? arrivalDate,
    Value<double?>? weightValue,
    Value<String?>? weightUnit,
    Value<String?>? managementMode,
    Value<String?>? currentMetric,
    Value<String?>? notes,
    Value<String?>? speciesDetailsJson,
    Value<String?>? legalStatus,
    Value<int>? avatarColorValue,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? operationId,
    Value<int>? rowid,
  }) {
    return PetsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      species: species ?? this.species,
      breedId: breedId ?? this.breedId,
      breedDisplayName: breedDisplayName ?? this.breedDisplayName,
      customBreedName: customBreedName ?? this.customBreedName,
      sex: sex ?? this.sex,
      birthDate: birthDate ?? this.birthDate,
      arrivalDate: arrivalDate ?? this.arrivalDate,
      weightValue: weightValue ?? this.weightValue,
      weightUnit: weightUnit ?? this.weightUnit,
      managementMode: managementMode ?? this.managementMode,
      currentMetric: currentMetric ?? this.currentMetric,
      notes: notes ?? this.notes,
      speciesDetailsJson: speciesDetailsJson ?? this.speciesDetailsJson,
      legalStatus: legalStatus ?? this.legalStatus,
      avatarColorValue: avatarColorValue ?? this.avatarColorValue,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      operationId: operationId ?? this.operationId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (species.present) {
      map['species'] = Variable<String>(species.value);
    }
    if (breedId.present) {
      map['breed_id'] = Variable<String>(breedId.value);
    }
    if (breedDisplayName.present) {
      map['breed_display_name'] = Variable<String>(breedDisplayName.value);
    }
    if (customBreedName.present) {
      map['custom_breed_name'] = Variable<String>(customBreedName.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (arrivalDate.present) {
      map['arrival_date'] = Variable<DateTime>(arrivalDate.value);
    }
    if (weightValue.present) {
      map['weight_value'] = Variable<double>(weightValue.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (managementMode.present) {
      map['management_mode'] = Variable<String>(managementMode.value);
    }
    if (currentMetric.present) {
      map['current_metric'] = Variable<String>(currentMetric.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (speciesDetailsJson.present) {
      map['species_details_json'] = Variable<String>(speciesDetailsJson.value);
    }
    if (legalStatus.present) {
      map['legal_status'] = Variable<String>(legalStatus.value);
    }
    if (avatarColorValue.present) {
      map['avatar_color_value'] = Variable<int>(avatarColorValue.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('name: $name, ')
          ..write('species: $species, ')
          ..write('breedId: $breedId, ')
          ..write('breedDisplayName: $breedDisplayName, ')
          ..write('customBreedName: $customBreedName, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('arrivalDate: $arrivalDate, ')
          ..write('weightValue: $weightValue, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('managementMode: $managementMode, ')
          ..write('currentMetric: $currentMetric, ')
          ..write('notes: $notes, ')
          ..write('speciesDetailsJson: $speciesDetailsJson, ')
          ..write('legalStatus: $legalStatus, ')
          ..write('avatarColorValue: $avatarColorValue, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('operationId: $operationId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferenceEntriesTable extends UserPreferenceEntries
    with TableInfo<$UserPreferenceEntriesTable, UserPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferenceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPetIdMeta = const VerificationMeta(
    'currentPetId',
  );
  @override
  late final GeneratedColumn<String> currentPetId = GeneratedColumn<String>(
    'current_pet_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _weightUnitPreferenceMeta =
      const VerificationMeta('weightUnitPreference');
  @override
  late final GeneratedColumn<String> weightUnitPreference =
      GeneratedColumn<String>(
        'weight_unit_preference',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _inAppRemindersEnabledMeta =
      const VerificationMeta('inAppRemindersEnabled');
  @override
  late final GeneratedColumn<bool> inAppRemindersEnabled =
      GeneratedColumn<bool>(
        'in_app_reminders_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("in_app_reminders_enabled" IN (0, 1))',
        ),
      );
  static const VerificationMeta _gentleMotionEnabledMeta =
      const VerificationMeta('gentleMotionEnabled');
  @override
  late final GeneratedColumn<bool> gentleMotionEnabled = GeneratedColumn<bool>(
    'gentle_motion_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gentle_motion_enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentPetId,
    weightUnitPreference,
    inAppRemindersEnabled,
    gentleMotionEnabled,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('current_pet_id')) {
      context.handle(
        _currentPetIdMeta,
        currentPetId.isAcceptableOrUnknown(
          data['current_pet_id']!,
          _currentPetIdMeta,
        ),
      );
    }
    if (data.containsKey('weight_unit_preference')) {
      context.handle(
        _weightUnitPreferenceMeta,
        weightUnitPreference.isAcceptableOrUnknown(
          data['weight_unit_preference']!,
          _weightUnitPreferenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weightUnitPreferenceMeta);
    }
    if (data.containsKey('in_app_reminders_enabled')) {
      context.handle(
        _inAppRemindersEnabledMeta,
        inAppRemindersEnabled.isAcceptableOrUnknown(
          data['in_app_reminders_enabled']!,
          _inAppRemindersEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inAppRemindersEnabledMeta);
    }
    if (data.containsKey('gentle_motion_enabled')) {
      context.handle(
        _gentleMotionEnabledMeta,
        gentleMotionEnabled.isAcceptableOrUnknown(
          data['gentle_motion_enabled']!,
          _gentleMotionEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gentleMotionEnabledMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currentPetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_pet_id'],
      ),
      weightUnitPreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit_preference'],
      )!,
      inAppRemindersEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_app_reminders_enabled'],
      )!,
      gentleMotionEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gentle_motion_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserPreferenceEntriesTable createAlias(String alias) {
    return $UserPreferenceEntriesTable(attachedDatabase, alias);
  }
}

class UserPreferenceRow extends DataClass
    implements Insertable<UserPreferenceRow> {
  final String id;
  final String? currentPetId;
  final String weightUnitPreference;
  final bool inAppRemindersEnabled;
  final bool gentleMotionEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserPreferenceRow({
    required this.id,
    this.currentPetId,
    required this.weightUnitPreference,
    required this.inAppRemindersEnabled,
    required this.gentleMotionEnabled,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || currentPetId != null) {
      map['current_pet_id'] = Variable<String>(currentPetId);
    }
    map['weight_unit_preference'] = Variable<String>(weightUnitPreference);
    map['in_app_reminders_enabled'] = Variable<bool>(inAppRemindersEnabled);
    map['gentle_motion_enabled'] = Variable<bool>(gentleMotionEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferenceEntriesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferenceEntriesCompanion(
      id: Value(id),
      currentPetId: currentPetId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPetId),
      weightUnitPreference: Value(weightUnitPreference),
      inAppRemindersEnabled: Value(inAppRemindersEnabled),
      gentleMotionEnabled: Value(gentleMotionEnabled),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferenceRow(
      id: serializer.fromJson<String>(json['id']),
      currentPetId: serializer.fromJson<String?>(json['currentPetId']),
      weightUnitPreference: serializer.fromJson<String>(
        json['weightUnitPreference'],
      ),
      inAppRemindersEnabled: serializer.fromJson<bool>(
        json['inAppRemindersEnabled'],
      ),
      gentleMotionEnabled: serializer.fromJson<bool>(
        json['gentleMotionEnabled'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currentPetId': serializer.toJson<String?>(currentPetId),
      'weightUnitPreference': serializer.toJson<String>(weightUnitPreference),
      'inAppRemindersEnabled': serializer.toJson<bool>(inAppRemindersEnabled),
      'gentleMotionEnabled': serializer.toJson<bool>(gentleMotionEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreferenceRow copyWith({
    String? id,
    Value<String?> currentPetId = const Value.absent(),
    String? weightUnitPreference,
    bool? inAppRemindersEnabled,
    bool? gentleMotionEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserPreferenceRow(
    id: id ?? this.id,
    currentPetId: currentPetId.present ? currentPetId.value : this.currentPetId,
    weightUnitPreference: weightUnitPreference ?? this.weightUnitPreference,
    inAppRemindersEnabled: inAppRemindersEnabled ?? this.inAppRemindersEnabled,
    gentleMotionEnabled: gentleMotionEnabled ?? this.gentleMotionEnabled,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserPreferenceRow copyWithCompanion(UserPreferenceEntriesCompanion data) {
    return UserPreferenceRow(
      id: data.id.present ? data.id.value : this.id,
      currentPetId: data.currentPetId.present
          ? data.currentPetId.value
          : this.currentPetId,
      weightUnitPreference: data.weightUnitPreference.present
          ? data.weightUnitPreference.value
          : this.weightUnitPreference,
      inAppRemindersEnabled: data.inAppRemindersEnabled.present
          ? data.inAppRemindersEnabled.value
          : this.inAppRemindersEnabled,
      gentleMotionEnabled: data.gentleMotionEnabled.present
          ? data.gentleMotionEnabled.value
          : this.gentleMotionEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferenceRow(')
          ..write('id: $id, ')
          ..write('currentPetId: $currentPetId, ')
          ..write('weightUnitPreference: $weightUnitPreference, ')
          ..write('inAppRemindersEnabled: $inAppRemindersEnabled, ')
          ..write('gentleMotionEnabled: $gentleMotionEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currentPetId,
    weightUnitPreference,
    inAppRemindersEnabled,
    gentleMotionEnabled,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferenceRow &&
          other.id == this.id &&
          other.currentPetId == this.currentPetId &&
          other.weightUnitPreference == this.weightUnitPreference &&
          other.inAppRemindersEnabled == this.inAppRemindersEnabled &&
          other.gentleMotionEnabled == this.gentleMotionEnabled &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserPreferenceEntriesCompanion
    extends UpdateCompanion<UserPreferenceRow> {
  final Value<String> id;
  final Value<String?> currentPetId;
  final Value<String> weightUnitPreference;
  final Value<bool> inAppRemindersEnabled;
  final Value<bool> gentleMotionEnabled;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferenceEntriesCompanion({
    this.id = const Value.absent(),
    this.currentPetId = const Value.absent(),
    this.weightUnitPreference = const Value.absent(),
    this.inAppRemindersEnabled = const Value.absent(),
    this.gentleMotionEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferenceEntriesCompanion.insert({
    required String id,
    this.currentPetId = const Value.absent(),
    required String weightUnitPreference,
    required bool inAppRemindersEnabled,
    required bool gentleMotionEnabled,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       weightUnitPreference = Value(weightUnitPreference),
       inAppRemindersEnabled = Value(inAppRemindersEnabled),
       gentleMotionEnabled = Value(gentleMotionEnabled),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserPreferenceRow> custom({
    Expression<String>? id,
    Expression<String>? currentPetId,
    Expression<String>? weightUnitPreference,
    Expression<bool>? inAppRemindersEnabled,
    Expression<bool>? gentleMotionEnabled,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentPetId != null) 'current_pet_id': currentPetId,
      if (weightUnitPreference != null)
        'weight_unit_preference': weightUnitPreference,
      if (inAppRemindersEnabled != null)
        'in_app_reminders_enabled': inAppRemindersEnabled,
      if (gentleMotionEnabled != null)
        'gentle_motion_enabled': gentleMotionEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferenceEntriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? currentPetId,
    Value<String>? weightUnitPreference,
    Value<bool>? inAppRemindersEnabled,
    Value<bool>? gentleMotionEnabled,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserPreferenceEntriesCompanion(
      id: id ?? this.id,
      currentPetId: currentPetId ?? this.currentPetId,
      weightUnitPreference: weightUnitPreference ?? this.weightUnitPreference,
      inAppRemindersEnabled:
          inAppRemindersEnabled ?? this.inAppRemindersEnabled,
      gentleMotionEnabled: gentleMotionEnabled ?? this.gentleMotionEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (currentPetId.present) {
      map['current_pet_id'] = Variable<String>(currentPetId.value);
    }
    if (weightUnitPreference.present) {
      map['weight_unit_preference'] = Variable<String>(
        weightUnitPreference.value,
      );
    }
    if (inAppRemindersEnabled.present) {
      map['in_app_reminders_enabled'] = Variable<bool>(
        inAppRemindersEnabled.value,
      );
    }
    if (gentleMotionEnabled.present) {
      map['gentle_motion_enabled'] = Variable<bool>(gentleMotionEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferenceEntriesCompanion(')
          ..write('id: $id, ')
          ..write('currentPetId: $currentPetId, ')
          ..write('weightUnitPreference: $weightUnitPreference, ')
          ..write('inAppRemindersEnabled: $inAppRemindersEnabled, ')
          ..write('gentleMotionEnabled: $gentleMotionEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetadataEntriesTable appMetadataEntries =
      $AppMetadataEntriesTable(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $UserPreferenceEntriesTable userPreferenceEntries =
      $UserPreferenceEntriesTable(this);
  late final Index petsOwnerActiveIdx = Index(
    'pets_owner_active_idx',
    'CREATE INDEX pets_owner_active_idx ON pets (owner_id, deleted_at)',
  );
  late final Index petsOperationIdUniqueIdx = Index(
    'pets_operation_id_unique_idx',
    'CREATE UNIQUE INDEX pets_operation_id_unique_idx ON pets (operation_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMetadataEntries,
    pets,
    userPreferenceEntries,
    petsOwnerActiveIdx,
    petsOperationIdUniqueIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_preferences', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$AppMetadataEntriesTableCreateCompanionBuilder =
    AppMetadataEntriesCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppMetadataEntriesTableUpdateCompanionBuilder =
    AppMetadataEntriesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppMetadataEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetadataEntriesTable> {
  $$AppMetadataEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetadataEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetadataEntriesTable> {
  $$AppMetadataEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetadataEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetadataEntriesTable> {
  $$AppMetadataEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppMetadataEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetadataEntriesTable,
          AppMetadataRow,
          $$AppMetadataEntriesTableFilterComposer,
          $$AppMetadataEntriesTableOrderingComposer,
          $$AppMetadataEntriesTableAnnotationComposer,
          $$AppMetadataEntriesTableCreateCompanionBuilder,
          $$AppMetadataEntriesTableUpdateCompanionBuilder,
          (
            AppMetadataRow,
            BaseReferences<
              _$AppDatabase,
              $AppMetadataEntriesTable,
              AppMetadataRow
            >,
          ),
          AppMetadataRow,
          PrefetchHooks Function()
        > {
  $$AppMetadataEntriesTableTableManager(
    _$AppDatabase db,
    $AppMetadataEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetadataEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetadataEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetadataEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataEntriesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppMetadataEntriesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetadataEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetadataEntriesTable,
      AppMetadataRow,
      $$AppMetadataEntriesTableFilterComposer,
      $$AppMetadataEntriesTableOrderingComposer,
      $$AppMetadataEntriesTableAnnotationComposer,
      $$AppMetadataEntriesTableCreateCompanionBuilder,
      $$AppMetadataEntriesTableUpdateCompanionBuilder,
      (
        AppMetadataRow,
        BaseReferences<_$AppDatabase, $AppMetadataEntriesTable, AppMetadataRow>,
      ),
      AppMetadataRow,
      PrefetchHooks Function()
    >;
typedef $$PetsTableCreateCompanionBuilder =
    PetsCompanion Function({
      required String id,
      required String ownerId,
      required String name,
      required String species,
      Value<String?> breedId,
      Value<String?> breedDisplayName,
      Value<String?> customBreedName,
      required String sex,
      Value<DateTime?> birthDate,
      Value<DateTime?> arrivalDate,
      Value<double?> weightValue,
      Value<String?> weightUnit,
      Value<String?> managementMode,
      Value<String?> currentMetric,
      Value<String?> notes,
      Value<String?> speciesDetailsJson,
      Value<String?> legalStatus,
      required int avatarColorValue,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<String?> operationId,
      Value<int> rowid,
    });
typedef $$PetsTableUpdateCompanionBuilder =
    PetsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> name,
      Value<String> species,
      Value<String?> breedId,
      Value<String?> breedDisplayName,
      Value<String?> customBreedName,
      Value<String> sex,
      Value<DateTime?> birthDate,
      Value<DateTime?> arrivalDate,
      Value<double?> weightValue,
      Value<String?> weightUnit,
      Value<String?> managementMode,
      Value<String?> currentMetric,
      Value<String?> notes,
      Value<String?> speciesDetailsJson,
      Value<String?> legalStatus,
      Value<int> avatarColorValue,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String?> operationId,
      Value<int> rowid,
    });

final class $$PetsTableReferences
    extends BaseReferences<_$AppDatabase, $PetsTable, PetRow> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $UserPreferenceEntriesTable,
    List<UserPreferenceRow>
  >
  _userPreferenceEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userPreferenceEntries,
        aliasName: 'pets__id__user_preferences__current_pet_id',
      );

  $$UserPreferenceEntriesTableProcessedTableManager
  get userPreferenceEntriesRefs {
    final manager = $$UserPreferenceEntriesTableTableManager(
      $_db,
      $_db.userPreferenceEntries,
    ).filter((f) => f.currentPetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userPreferenceEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetsTableFilterComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get breedDisplayName => $composableBuilder(
    column: $table.breedDisplayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customBreedName => $composableBuilder(
    column: $table.customBreedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivalDate => $composableBuilder(
    column: $table.arrivalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightValue => $composableBuilder(
    column: $table.weightValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get managementMode => $composableBuilder(
    column: $table.managementMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentMetric => $composableBuilder(
    column: $table.currentMetric,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get speciesDetailsJson => $composableBuilder(
    column: $table.speciesDetailsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get legalStatus => $composableBuilder(
    column: $table.legalStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userPreferenceEntriesRefs(
    Expression<bool> Function($$UserPreferenceEntriesTableFilterComposer f) f,
  ) {
    final $$UserPreferenceEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userPreferenceEntries,
          getReferencedColumn: (t) => t.currentPetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserPreferenceEntriesTableFilterComposer(
                $db: $db,
                $table: $db.userPreferenceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PetsTableOrderingComposer extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get species => $composableBuilder(
    column: $table.species,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breedId => $composableBuilder(
    column: $table.breedId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get breedDisplayName => $composableBuilder(
    column: $table.breedDisplayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customBreedName => $composableBuilder(
    column: $table.customBreedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivalDate => $composableBuilder(
    column: $table.arrivalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightValue => $composableBuilder(
    column: $table.weightValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get managementMode => $composableBuilder(
    column: $table.managementMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentMetric => $composableBuilder(
    column: $table.currentMetric,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get speciesDetailsJson => $composableBuilder(
    column: $table.speciesDetailsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legalStatus => $composableBuilder(
    column: $table.legalStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetsTable> {
  $$PetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get species =>
      $composableBuilder(column: $table.species, builder: (column) => column);

  GeneratedColumn<String> get breedId =>
      $composableBuilder(column: $table.breedId, builder: (column) => column);

  GeneratedColumn<String> get breedDisplayName => $composableBuilder(
    column: $table.breedDisplayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customBreedName => $composableBuilder(
    column: $table.customBreedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<DateTime> get arrivalDate => $composableBuilder(
    column: $table.arrivalDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weightValue => $composableBuilder(
    column: $table.weightValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get managementMode => $composableBuilder(
    column: $table.managementMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currentMetric => $composableBuilder(
    column: $table.currentMetric,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get speciesDetailsJson => $composableBuilder(
    column: $table.speciesDetailsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get legalStatus => $composableBuilder(
    column: $table.legalStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get avatarColorValue => $composableBuilder(
    column: $table.avatarColorValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  Expression<T> userPreferenceEntriesRefs<T extends Object>(
    Expression<T> Function($$UserPreferenceEntriesTableAnnotationComposer a) f,
  ) {
    final $$UserPreferenceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userPreferenceEntries,
          getReferencedColumn: (t) => t.currentPetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserPreferenceEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.userPreferenceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetsTable,
          PetRow,
          $$PetsTableFilterComposer,
          $$PetsTableOrderingComposer,
          $$PetsTableAnnotationComposer,
          $$PetsTableCreateCompanionBuilder,
          $$PetsTableUpdateCompanionBuilder,
          (PetRow, $$PetsTableReferences),
          PetRow,
          PrefetchHooks Function({bool userPreferenceEntriesRefs})
        > {
  $$PetsTableTableManager(_$AppDatabase db, $PetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> species = const Value.absent(),
                Value<String?> breedId = const Value.absent(),
                Value<String?> breedDisplayName = const Value.absent(),
                Value<String?> customBreedName = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<DateTime?> birthDate = const Value.absent(),
                Value<DateTime?> arrivalDate = const Value.absent(),
                Value<double?> weightValue = const Value.absent(),
                Value<String?> weightUnit = const Value.absent(),
                Value<String?> managementMode = const Value.absent(),
                Value<String?> currentMetric = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> speciesDetailsJson = const Value.absent(),
                Value<String?> legalStatus = const Value.absent(),
                Value<int> avatarColorValue = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> operationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion(
                id: id,
                ownerId: ownerId,
                name: name,
                species: species,
                breedId: breedId,
                breedDisplayName: breedDisplayName,
                customBreedName: customBreedName,
                sex: sex,
                birthDate: birthDate,
                arrivalDate: arrivalDate,
                weightValue: weightValue,
                weightUnit: weightUnit,
                managementMode: managementMode,
                currentMetric: currentMetric,
                notes: notes,
                speciesDetailsJson: speciesDetailsJson,
                legalStatus: legalStatus,
                avatarColorValue: avatarColorValue,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                operationId: operationId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String name,
                required String species,
                Value<String?> breedId = const Value.absent(),
                Value<String?> breedDisplayName = const Value.absent(),
                Value<String?> customBreedName = const Value.absent(),
                required String sex,
                Value<DateTime?> birthDate = const Value.absent(),
                Value<DateTime?> arrivalDate = const Value.absent(),
                Value<double?> weightValue = const Value.absent(),
                Value<String?> weightUnit = const Value.absent(),
                Value<String?> managementMode = const Value.absent(),
                Value<String?> currentMetric = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> speciesDetailsJson = const Value.absent(),
                Value<String?> legalStatus = const Value.absent(),
                required int avatarColorValue,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> operationId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetsCompanion.insert(
                id: id,
                ownerId: ownerId,
                name: name,
                species: species,
                breedId: breedId,
                breedDisplayName: breedDisplayName,
                customBreedName: customBreedName,
                sex: sex,
                birthDate: birthDate,
                arrivalDate: arrivalDate,
                weightValue: weightValue,
                weightUnit: weightUnit,
                managementMode: managementMode,
                currentMetric: currentMetric,
                notes: notes,
                speciesDetailsJson: speciesDetailsJson,
                legalStatus: legalStatus,
                avatarColorValue: avatarColorValue,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                operationId: operationId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$PetsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({userPreferenceEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userPreferenceEntriesRefs) db.userPreferenceEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userPreferenceEntriesRefs)
                    await $_getPrefetchedData<
                      PetRow,
                      $PetsTable,
                      UserPreferenceRow
                    >(
                      currentTable: table,
                      referencedTable: $$PetsTableReferences
                          ._userPreferenceEntriesRefsTable(db),
                      managerFromTypedResult: (p0) => $$PetsTableReferences(
                        db,
                        table,
                        p0,
                      ).userPreferenceEntriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.currentPetId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetsTable,
      PetRow,
      $$PetsTableFilterComposer,
      $$PetsTableOrderingComposer,
      $$PetsTableAnnotationComposer,
      $$PetsTableCreateCompanionBuilder,
      $$PetsTableUpdateCompanionBuilder,
      (PetRow, $$PetsTableReferences),
      PetRow,
      PrefetchHooks Function({bool userPreferenceEntriesRefs})
    >;
typedef $$UserPreferenceEntriesTableCreateCompanionBuilder =
    UserPreferenceEntriesCompanion Function({
      required String id,
      Value<String?> currentPetId,
      required String weightUnitPreference,
      required bool inAppRemindersEnabled,
      required bool gentleMotionEnabled,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserPreferenceEntriesTableUpdateCompanionBuilder =
    UserPreferenceEntriesCompanion Function({
      Value<String> id,
      Value<String?> currentPetId,
      Value<String> weightUnitPreference,
      Value<bool> inAppRemindersEnabled,
      Value<bool> gentleMotionEnabled,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$UserPreferenceEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UserPreferenceEntriesTable,
          UserPreferenceRow
        > {
  $$UserPreferenceEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _currentPetIdTable(_$AppDatabase db) =>
      db.pets.createAlias('user_preferences__current_pet_id__pets__id');

  $$PetsTableProcessedTableManager? get currentPetId {
    final $_column = $_itemColumn<String>('current_pet_id');
    if ($_column == null) return null;
    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_currentPetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserPreferenceEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferenceEntriesTable> {
  $$UserPreferenceEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnitPreference => $composableBuilder(
    column: $table.weightUnitPreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inAppRemindersEnabled => $composableBuilder(
    column: $table.inAppRemindersEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gentleMotionEnabled => $composableBuilder(
    column: $table.gentleMotionEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get currentPetId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentPetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableFilterComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferenceEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferenceEntriesTable> {
  $$UserPreferenceEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnitPreference => $composableBuilder(
    column: $table.weightUnitPreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inAppRemindersEnabled => $composableBuilder(
    column: $table.inAppRemindersEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gentleMotionEnabled => $composableBuilder(
    column: $table.gentleMotionEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get currentPetId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentPetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableOrderingComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferenceEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferenceEntriesTable> {
  $$UserPreferenceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weightUnitPreference => $composableBuilder(
    column: $table.weightUnitPreference,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get inAppRemindersEnabled => $composableBuilder(
    column: $table.inAppRemindersEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gentleMotionEnabled => $composableBuilder(
    column: $table.gentleMotionEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get currentPetId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.currentPetId,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetsTableAnnotationComposer(
            $db: $db,
            $table: $db.pets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferenceEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferenceEntriesTable,
          UserPreferenceRow,
          $$UserPreferenceEntriesTableFilterComposer,
          $$UserPreferenceEntriesTableOrderingComposer,
          $$UserPreferenceEntriesTableAnnotationComposer,
          $$UserPreferenceEntriesTableCreateCompanionBuilder,
          $$UserPreferenceEntriesTableUpdateCompanionBuilder,
          (UserPreferenceRow, $$UserPreferenceEntriesTableReferences),
          UserPreferenceRow,
          PrefetchHooks Function({bool currentPetId})
        > {
  $$UserPreferenceEntriesTableTableManager(
    _$AppDatabase db,
    $UserPreferenceEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferenceEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserPreferenceEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserPreferenceEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> currentPetId = const Value.absent(),
                Value<String> weightUnitPreference = const Value.absent(),
                Value<bool> inAppRemindersEnabled = const Value.absent(),
                Value<bool> gentleMotionEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferenceEntriesCompanion(
                id: id,
                currentPetId: currentPetId,
                weightUnitPreference: weightUnitPreference,
                inAppRemindersEnabled: inAppRemindersEnabled,
                gentleMotionEnabled: gentleMotionEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> currentPetId = const Value.absent(),
                required String weightUnitPreference,
                required bool inAppRemindersEnabled,
                required bool gentleMotionEnabled,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserPreferenceEntriesCompanion.insert(
                id: id,
                currentPetId: currentPetId,
                weightUnitPreference: weightUnitPreference,
                inAppRemindersEnabled: inAppRemindersEnabled,
                gentleMotionEnabled: gentleMotionEnabled,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserPreferenceEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({currentPetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (currentPetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.currentPetId,
                                referencedTable:
                                    $$UserPreferenceEntriesTableReferences
                                        ._currentPetIdTable(db),
                                referencedColumn:
                                    $$UserPreferenceEntriesTableReferences
                                        ._currentPetIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserPreferenceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferenceEntriesTable,
      UserPreferenceRow,
      $$UserPreferenceEntriesTableFilterComposer,
      $$UserPreferenceEntriesTableOrderingComposer,
      $$UserPreferenceEntriesTableAnnotationComposer,
      $$UserPreferenceEntriesTableCreateCompanionBuilder,
      $$UserPreferenceEntriesTableUpdateCompanionBuilder,
      (UserPreferenceRow, $$UserPreferenceEntriesTableReferences),
      UserPreferenceRow,
      PrefetchHooks Function({bool currentPetId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetadataEntriesTableTableManager get appMetadataEntries =>
      $$AppMetadataEntriesTableTableManager(_db, _db.appMetadataEntries);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$UserPreferenceEntriesTableTableManager get userPreferenceEntries =>
      $$UserPreferenceEntriesTableTableManager(_db, _db.userPreferenceEntries);
}
