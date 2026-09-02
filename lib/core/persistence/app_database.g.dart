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

class $MediaAssetsTable extends MediaAssets
    with TableInfo<$MediaAssetsTable, MediaAssetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (media_type = \'image\')',
  );
  static const VerificationMeta _localStorageKeyMeta = const VerificationMeta(
    'localStorageKey',
  );
  @override
  late final GeneratedColumn<String> localStorageKey = GeneratedColumn<String>(
    'local_storage_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mediaType,
    localStorageKey,
    mimeType,
    width,
    height,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAssetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('local_storage_key')) {
      context.handle(
        _localStorageKeyMeta,
        localStorageKey.isAcceptableOrUnknown(
          data['local_storage_key']!,
          _localStorageKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localStorageKeyMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaAssetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAssetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      localStorageKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_storage_key'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaAssetsTable createAlias(String alias) {
    return $MediaAssetsTable(attachedDatabase, alias);
  }
}

class MediaAssetRow extends DataClass implements Insertable<MediaAssetRow> {
  final String id;
  final String mediaType;
  final String localStorageKey;
  final String? mimeType;
  final int? width;
  final int? height;
  final DateTime createdAt;
  const MediaAssetRow({
    required this.id,
    required this.mediaType,
    required this.localStorageKey,
    this.mimeType,
    this.width,
    this.height,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['media_type'] = Variable<String>(mediaType);
    map['local_storage_key'] = Variable<String>(localStorageKey);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediaAssetsCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetsCompanion(
      id: Value(id),
      mediaType: Value(mediaType),
      localStorageKey: Value(localStorageKey),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      createdAt: Value(createdAt),
    );
  }

  factory MediaAssetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAssetRow(
      id: serializer.fromJson<String>(json['id']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      localStorageKey: serializer.fromJson<String>(json['localStorageKey']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mediaType': serializer.toJson<String>(mediaType),
      'localStorageKey': serializer.toJson<String>(localStorageKey),
      'mimeType': serializer.toJson<String?>(mimeType),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MediaAssetRow copyWith({
    String? id,
    String? mediaType,
    String? localStorageKey,
    Value<String?> mimeType = const Value.absent(),
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    DateTime? createdAt,
  }) => MediaAssetRow(
    id: id ?? this.id,
    mediaType: mediaType ?? this.mediaType,
    localStorageKey: localStorageKey ?? this.localStorageKey,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    createdAt: createdAt ?? this.createdAt,
  );
  MediaAssetRow copyWithCompanion(MediaAssetsCompanion data) {
    return MediaAssetRow(
      id: data.id.present ? data.id.value : this.id,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      localStorageKey: data.localStorageKey.present
          ? data.localStorageKey.value
          : this.localStorageKey,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetRow(')
          ..write('id: $id, ')
          ..write('mediaType: $mediaType, ')
          ..write('localStorageKey: $localStorageKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mediaType,
    localStorageKey,
    mimeType,
    width,
    height,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAssetRow &&
          other.id == this.id &&
          other.mediaType == this.mediaType &&
          other.localStorageKey == this.localStorageKey &&
          other.mimeType == this.mimeType &&
          other.width == this.width &&
          other.height == this.height &&
          other.createdAt == this.createdAt);
}

class MediaAssetsCompanion extends UpdateCompanion<MediaAssetRow> {
  final Value<String> id;
  final Value<String> mediaType;
  final Value<String> localStorageKey;
  final Value<String?> mimeType;
  final Value<int?> width;
  final Value<int?> height;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MediaAssetsCompanion({
    this.id = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.localStorageKey = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetsCompanion.insert({
    required String id,
    required String mediaType,
    required String localStorageKey,
    this.mimeType = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mediaType = Value(mediaType),
       localStorageKey = Value(localStorageKey),
       createdAt = Value(createdAt);
  static Insertable<MediaAssetRow> custom({
    Expression<String>? id,
    Expression<String>? mediaType,
    Expression<String>? localStorageKey,
    Expression<String>? mimeType,
    Expression<int>? width,
    Expression<int>? height,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaType != null) 'media_type': mediaType,
      if (localStorageKey != null) 'local_storage_key': localStorageKey,
      if (mimeType != null) 'mime_type': mimeType,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? mediaType,
    Value<String>? localStorageKey,
    Value<String?>? mimeType,
    Value<int?>? width,
    Value<int?>? height,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MediaAssetsCompanion(
      id: id ?? this.id,
      mediaType: mediaType ?? this.mediaType,
      localStorageKey: localStorageKey ?? this.localStorageKey,
      mimeType: mimeType ?? this.mimeType,
      width: width ?? this.width,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (localStorageKey.present) {
      map['local_storage_key'] = Variable<String>(localStorageKey.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetsCompanion(')
          ..write('id: $id, ')
          ..write('mediaType: $mediaType, ')
          ..write('localStorageKey: $localStorageKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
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
  static const VerificationMeta _avatarMediaIdMeta = const VerificationMeta(
    'avatarMediaId',
  );
  @override
  late final GeneratedColumn<String> avatarMediaId = GeneratedColumn<String>(
    'avatar_media_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_assets (id) ON DELETE RESTRICT',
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
    avatarMediaId,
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
    if (data.containsKey('avatar_media_id')) {
      context.handle(
        _avatarMediaIdMeta,
        avatarMediaId.isAcceptableOrUnknown(
          data['avatar_media_id']!,
          _avatarMediaIdMeta,
        ),
      );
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
      avatarMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_media_id'],
      ),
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
  final String? avatarMediaId;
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
    this.avatarMediaId,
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
    if (!nullToAbsent || avatarMediaId != null) {
      map['avatar_media_id'] = Variable<String>(avatarMediaId);
    }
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
      avatarMediaId: avatarMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarMediaId),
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
      avatarMediaId: serializer.fromJson<String?>(json['avatarMediaId']),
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
      'avatarMediaId': serializer.toJson<String?>(avatarMediaId),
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
    Value<String?> avatarMediaId = const Value.absent(),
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
    avatarMediaId: avatarMediaId.present
        ? avatarMediaId.value
        : this.avatarMediaId,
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
      avatarMediaId: data.avatarMediaId.present
          ? data.avatarMediaId.value
          : this.avatarMediaId,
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
          ..write('avatarMediaId: $avatarMediaId, ')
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
    avatarMediaId,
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
          other.avatarMediaId == this.avatarMediaId &&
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
  final Value<String?> avatarMediaId;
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
    this.avatarMediaId = const Value.absent(),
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
    this.avatarMediaId = const Value.absent(),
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
    Expression<String>? avatarMediaId,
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
      if (avatarMediaId != null) 'avatar_media_id': avatarMediaId,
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
    Value<String?>? avatarMediaId,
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
      avatarMediaId: avatarMediaId ?? this.avatarMediaId,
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
    if (avatarMediaId.present) {
      map['avatar_media_id'] = Variable<String>(avatarMediaId.value);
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
          ..write('avatarMediaId: $avatarMediaId, ')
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

class $PetRecordsTable extends PetRecords
    with TableInfo<$PetRecordsTable, PetRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _recordTypeMeta = const VerificationMeta(
    'recordType',
  );
  @override
  late final GeneratedColumn<String> recordType = GeneratedColumn<String>(
    'record_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (record_type IN (\'daily_note\',\'feeding\',\'drinking\',\'elimination\',\'weight\',\'health\',\'vaccine\',\'deworming\',\'medication\',\'walk\',\'cage_cleaning\',\'molt\',\'water_temperature\',\'water_change\',\'water_quality\',\'aquarium_cleaning\',\'temperature\',\'humidity\',\'shed\',\'lighting_check\',\'activity\',\'custom\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100)',
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customTypeNameMeta = const VerificationMeta(
    'customTypeName',
  );
  @override
  late final GeneratedColumn<String> customTypeName = GeneratedColumn<String>(
    'custom_type_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueLabelMeta = const VerificationMeta(
    'valueLabel',
  );
  @override
  late final GeneratedColumn<String> valueLabel = GeneratedColumn<String>(
    'value_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    recordType,
    title,
    content,
    customTypeName,
    valueLabel,
    weightValue,
    weightUnit,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pet_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('record_type')) {
      context.handle(
        _recordTypeMeta,
        recordType.isAcceptableOrUnknown(data['record_type']!, _recordTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_recordTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('custom_type_name')) {
      context.handle(
        _customTypeNameMeta,
        customTypeName.isAcceptableOrUnknown(
          data['custom_type_name']!,
          _customTypeNameMeta,
        ),
      );
    }
    if (data.containsKey('value_label')) {
      context.handle(
        _valueLabelMeta,
        valueLabel.isAcceptableOrUnknown(data['value_label']!, _valueLabelMeta),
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
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, petId},
  ];
  @override
  PetRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      recordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      ),
      customTypeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_type_name'],
      ),
      valueLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_label'],
      ),
      weightValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_value'],
      ),
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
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
    );
  }

  @override
  $PetRecordsTable createAlias(String alias) {
    return $PetRecordsTable(attachedDatabase, alias);
  }
}

class PetRecordRow extends DataClass implements Insertable<PetRecordRow> {
  final String id;
  final String petId;
  final String recordType;
  final String title;
  final String? content;
  final String? customTypeName;
  final String? valueLabel;
  final double? weightValue;
  final String? weightUnit;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PetRecordRow({
    required this.id,
    required this.petId,
    required this.recordType,
    required this.title,
    this.content,
    this.customTypeName,
    this.valueLabel,
    this.weightValue,
    this.weightUnit,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['record_type'] = Variable<String>(recordType);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || content != null) {
      map['content'] = Variable<String>(content);
    }
    if (!nullToAbsent || customTypeName != null) {
      map['custom_type_name'] = Variable<String>(customTypeName);
    }
    if (!nullToAbsent || valueLabel != null) {
      map['value_label'] = Variable<String>(valueLabel);
    }
    if (!nullToAbsent || weightValue != null) {
      map['weight_value'] = Variable<double>(weightValue);
    }
    if (!nullToAbsent || weightUnit != null) {
      map['weight_unit'] = Variable<String>(weightUnit);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PetRecordsCompanion toCompanion(bool nullToAbsent) {
    return PetRecordsCompanion(
      id: Value(id),
      petId: Value(petId),
      recordType: Value(recordType),
      title: Value(title),
      content: content == null && nullToAbsent
          ? const Value.absent()
          : Value(content),
      customTypeName: customTypeName == null && nullToAbsent
          ? const Value.absent()
          : Value(customTypeName),
      valueLabel: valueLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(valueLabel),
      weightValue: weightValue == null && nullToAbsent
          ? const Value.absent()
          : Value(weightValue),
      weightUnit: weightUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(weightUnit),
      occurredAt: Value(occurredAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PetRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetRecordRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      recordType: serializer.fromJson<String>(json['recordType']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String?>(json['content']),
      customTypeName: serializer.fromJson<String?>(json['customTypeName']),
      valueLabel: serializer.fromJson<String?>(json['valueLabel']),
      weightValue: serializer.fromJson<double?>(json['weightValue']),
      weightUnit: serializer.fromJson<String?>(json['weightUnit']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'recordType': serializer.toJson<String>(recordType),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String?>(content),
      'customTypeName': serializer.toJson<String?>(customTypeName),
      'valueLabel': serializer.toJson<String?>(valueLabel),
      'weightValue': serializer.toJson<double?>(weightValue),
      'weightUnit': serializer.toJson<String?>(weightUnit),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PetRecordRow copyWith({
    String? id,
    String? petId,
    String? recordType,
    String? title,
    Value<String?> content = const Value.absent(),
    Value<String?> customTypeName = const Value.absent(),
    Value<String?> valueLabel = const Value.absent(),
    Value<double?> weightValue = const Value.absent(),
    Value<String?> weightUnit = const Value.absent(),
    DateTime? occurredAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PetRecordRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    recordType: recordType ?? this.recordType,
    title: title ?? this.title,
    content: content.present ? content.value : this.content,
    customTypeName: customTypeName.present
        ? customTypeName.value
        : this.customTypeName,
    valueLabel: valueLabel.present ? valueLabel.value : this.valueLabel,
    weightValue: weightValue.present ? weightValue.value : this.weightValue,
    weightUnit: weightUnit.present ? weightUnit.value : this.weightUnit,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PetRecordRow copyWithCompanion(PetRecordsCompanion data) {
    return PetRecordRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      recordType: data.recordType.present
          ? data.recordType.value
          : this.recordType,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      customTypeName: data.customTypeName.present
          ? data.customTypeName.value
          : this.customTypeName,
      valueLabel: data.valueLabel.present
          ? data.valueLabel.value
          : this.valueLabel,
      weightValue: data.weightValue.present
          ? data.weightValue.value
          : this.weightValue,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetRecordRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordType: $recordType, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('customTypeName: $customTypeName, ')
          ..write('valueLabel: $valueLabel, ')
          ..write('weightValue: $weightValue, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    recordType,
    title,
    content,
    customTypeName,
    valueLabel,
    weightValue,
    weightUnit,
    occurredAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetRecordRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.recordType == this.recordType &&
          other.title == this.title &&
          other.content == this.content &&
          other.customTypeName == this.customTypeName &&
          other.valueLabel == this.valueLabel &&
          other.weightValue == this.weightValue &&
          other.weightUnit == this.weightUnit &&
          other.occurredAt == this.occurredAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PetRecordsCompanion extends UpdateCompanion<PetRecordRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> recordType;
  final Value<String> title;
  final Value<String?> content;
  final Value<String?> customTypeName;
  final Value<String?> valueLabel;
  final Value<double?> weightValue;
  final Value<String?> weightUnit;
  final Value<DateTime> occurredAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PetRecordsCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.recordType = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.customTypeName = const Value.absent(),
    this.valueLabel = const Value.absent(),
    this.weightValue = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PetRecordsCompanion.insert({
    required String id,
    required String petId,
    required String recordType,
    required String title,
    this.content = const Value.absent(),
    this.customTypeName = const Value.absent(),
    this.valueLabel = const Value.absent(),
    this.weightValue = const Value.absent(),
    this.weightUnit = const Value.absent(),
    required DateTime occurredAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       recordType = Value(recordType),
       title = Value(title),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PetRecordRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? recordType,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? customTypeName,
    Expression<String>? valueLabel,
    Expression<double>? weightValue,
    Expression<String>? weightUnit,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (recordType != null) 'record_type': recordType,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (customTypeName != null) 'custom_type_name': customTypeName,
      if (valueLabel != null) 'value_label': valueLabel,
      if (weightValue != null) 'weight_value': weightValue,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PetRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? recordType,
    Value<String>? title,
    Value<String?>? content,
    Value<String?>? customTypeName,
    Value<String?>? valueLabel,
    Value<double?>? weightValue,
    Value<String?>? weightUnit,
    Value<DateTime>? occurredAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PetRecordsCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      recordType: recordType ?? this.recordType,
      title: title ?? this.title,
      content: content ?? this.content,
      customTypeName: customTypeName ?? this.customTypeName,
      valueLabel: valueLabel ?? this.valueLabel,
      weightValue: weightValue ?? this.weightValue,
      weightUnit: weightUnit ?? this.weightUnit,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (recordType.present) {
      map['record_type'] = Variable<String>(recordType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (customTypeName.present) {
      map['custom_type_name'] = Variable<String>(customTypeName.value);
    }
    if (valueLabel.present) {
      map['value_label'] = Variable<String>(valueLabel.value);
    }
    if (weightValue.present) {
      map['weight_value'] = Variable<double>(weightValue.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetRecordsCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('recordType: $recordType, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('customTypeName: $customTypeName, ')
          ..write('valueLabel: $valueLabel, ')
          ..write('weightValue: $weightValue, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PetRecordMediaLinksTable extends PetRecordMediaLinks
    with TableInfo<$PetRecordMediaLinksTable, PetRecordMediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PetRecordMediaLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pet_records (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _mediaAssetIdMeta = const VerificationMeta(
    'mediaAssetId',
  );
  @override
  late final GeneratedColumn<String> mediaAssetId = GeneratedColumn<String>(
    'media_asset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_assets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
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
  @override
  List<GeneratedColumn> get $columns => [
    recordId,
    mediaAssetId,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pet_record_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<PetRecordMediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('media_asset_id')) {
      context.handle(
        _mediaAssetIdMeta,
        mediaAssetId.isAcceptableOrUnknown(
          data['media_asset_id']!,
          _mediaAssetIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mediaAssetIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {recordId, mediaAssetId};
  @override
  PetRecordMediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PetRecordMediaRow(
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      mediaAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_asset_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PetRecordMediaLinksTable createAlias(String alias) {
    return $PetRecordMediaLinksTable(attachedDatabase, alias);
  }
}

class PetRecordMediaRow extends DataClass
    implements Insertable<PetRecordMediaRow> {
  final String recordId;
  final String mediaAssetId;
  final int sortOrder;
  final DateTime createdAt;
  const PetRecordMediaRow({
    required this.recordId,
    required this.mediaAssetId,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['record_id'] = Variable<String>(recordId);
    map['media_asset_id'] = Variable<String>(mediaAssetId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PetRecordMediaLinksCompanion toCompanion(bool nullToAbsent) {
    return PetRecordMediaLinksCompanion(
      recordId: Value(recordId),
      mediaAssetId: Value(mediaAssetId),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory PetRecordMediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PetRecordMediaRow(
      recordId: serializer.fromJson<String>(json['recordId']),
      mediaAssetId: serializer.fromJson<String>(json['mediaAssetId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'recordId': serializer.toJson<String>(recordId),
      'mediaAssetId': serializer.toJson<String>(mediaAssetId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PetRecordMediaRow copyWith({
    String? recordId,
    String? mediaAssetId,
    int? sortOrder,
    DateTime? createdAt,
  }) => PetRecordMediaRow(
    recordId: recordId ?? this.recordId,
    mediaAssetId: mediaAssetId ?? this.mediaAssetId,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  PetRecordMediaRow copyWithCompanion(PetRecordMediaLinksCompanion data) {
    return PetRecordMediaRow(
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      mediaAssetId: data.mediaAssetId.present
          ? data.mediaAssetId.value
          : this.mediaAssetId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PetRecordMediaRow(')
          ..write('recordId: $recordId, ')
          ..write('mediaAssetId: $mediaAssetId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(recordId, mediaAssetId, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PetRecordMediaRow &&
          other.recordId == this.recordId &&
          other.mediaAssetId == this.mediaAssetId &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class PetRecordMediaLinksCompanion extends UpdateCompanion<PetRecordMediaRow> {
  final Value<String> recordId;
  final Value<String> mediaAssetId;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PetRecordMediaLinksCompanion({
    this.recordId = const Value.absent(),
    this.mediaAssetId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PetRecordMediaLinksCompanion.insert({
    required String recordId,
    required String mediaAssetId,
    required int sortOrder,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : recordId = Value(recordId),
       mediaAssetId = Value(mediaAssetId),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt);
  static Insertable<PetRecordMediaRow> custom({
    Expression<String>? recordId,
    Expression<String>? mediaAssetId,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (recordId != null) 'record_id': recordId,
      if (mediaAssetId != null) 'media_asset_id': mediaAssetId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PetRecordMediaLinksCompanion copyWith({
    Value<String>? recordId,
    Value<String>? mediaAssetId,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PetRecordMediaLinksCompanion(
      recordId: recordId ?? this.recordId,
      mediaAssetId: mediaAssetId ?? this.mediaAssetId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (mediaAssetId.present) {
      map['media_asset_id'] = Variable<String>(mediaAssetId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PetRecordMediaLinksCompanion(')
          ..write('recordId: $recordId, ')
          ..write('mediaAssetId: $mediaAssetId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _reminderTypeMeta = const VerificationMeta(
    'reminderType',
  );
  @override
  late final GeneratedColumn<String> reminderType = GeneratedColumn<String>(
    'reminder_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (reminder_type IN (\'vaccine\',\'deworming\',\'checkup\',\'bathing\',\'medication\',\'nail_trim\',\'water_change\',\'enclosure_cleaning\',\'feeding\',\'drinking\',\'walk\',\'water_quality\',\'lighting_check\',\'custom\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 60)',
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repeatKindMeta = const VerificationMeta(
    'repeatKind',
  );
  @override
  late final GeneratedColumn<String> repeatKind = GeneratedColumn<String>(
    'repeat_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'once\' CHECK (repeat_kind IN (\'once\',\'daily\',\'every_n_days\',\'weekly\',\'monthly\'))',
    defaultValue: const CustomExpression('\'once\''),
  );
  static const VerificationMeta _repeatIntervalDaysMeta =
      const VerificationMeta('repeatIntervalDays');
  @override
  late final GeneratedColumn<int> repeatIntervalDays = GeneratedColumn<int>(
    'repeat_interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatWeekdaysMaskMeta =
      const VerificationMeta('repeatWeekdaysMask');
  @override
  late final GeneratedColumn<int> repeatWeekdaysMask = GeneratedColumn<int>(
    'repeat_weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatMonthDayMeta = const VerificationMeta(
    'repeatMonthDay',
  );
  @override
  late final GeneratedColumn<int> repeatMonthDay = GeneratedColumn<int>(
    'repeat_month_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isImportantMeta = const VerificationMeta(
    'isImportant',
  );
  @override
  late final GeneratedColumn<bool> isImportant = GeneratedColumn<bool>(
    'is_important',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_important" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    petId,
    reminderType,
    title,
    scheduledAt,
    repeatKind,
    repeatIntervalDays,
    repeatWeekdaysMask,
    repeatMonthDay,
    isEnabled,
    isPinned,
    isImportant,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('reminder_type')) {
      context.handle(
        _reminderTypeMeta,
        reminderType.isAcceptableOrUnknown(
          data['reminder_type']!,
          _reminderTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('repeat_kind')) {
      context.handle(
        _repeatKindMeta,
        repeatKind.isAcceptableOrUnknown(data['repeat_kind']!, _repeatKindMeta),
      );
    }
    if (data.containsKey('repeat_interval_days')) {
      context.handle(
        _repeatIntervalDaysMeta,
        repeatIntervalDays.isAcceptableOrUnknown(
          data['repeat_interval_days']!,
          _repeatIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('repeat_weekdays_mask')) {
      context.handle(
        _repeatWeekdaysMaskMeta,
        repeatWeekdaysMask.isAcceptableOrUnknown(
          data['repeat_weekdays_mask']!,
          _repeatWeekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('repeat_month_day')) {
      context.handle(
        _repeatMonthDayMeta,
        repeatMonthDay.isAcceptableOrUnknown(
          data['repeat_month_day']!,
          _repeatMonthDayMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_important')) {
      context.handle(
        _isImportantMeta,
        isImportant.isAcceptableOrUnknown(
          data['is_important']!,
          _isImportantMeta,
        ),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, petId},
  ];
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      reminderType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      repeatKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_kind'],
      )!,
      repeatIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_interval_days'],
      ),
      repeatWeekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_weekdays_mask'],
      ),
      repeatMonthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_month_day'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isImportant: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_important'],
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
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  final String id;
  final String petId;
  final String reminderType;
  final String title;
  final DateTime scheduledAt;
  final String repeatKind;
  final int? repeatIntervalDays;
  final int? repeatWeekdaysMask;
  final int? repeatMonthDay;
  final bool isEnabled;
  final bool isPinned;
  final bool isImportant;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ReminderRow({
    required this.id,
    required this.petId,
    required this.reminderType,
    required this.title,
    required this.scheduledAt,
    required this.repeatKind,
    this.repeatIntervalDays,
    this.repeatWeekdaysMask,
    this.repeatMonthDay,
    required this.isEnabled,
    required this.isPinned,
    required this.isImportant,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['reminder_type'] = Variable<String>(reminderType);
    map['title'] = Variable<String>(title);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    map['repeat_kind'] = Variable<String>(repeatKind);
    if (!nullToAbsent || repeatIntervalDays != null) {
      map['repeat_interval_days'] = Variable<int>(repeatIntervalDays);
    }
    if (!nullToAbsent || repeatWeekdaysMask != null) {
      map['repeat_weekdays_mask'] = Variable<int>(repeatWeekdaysMask);
    }
    if (!nullToAbsent || repeatMonthDay != null) {
      map['repeat_month_day'] = Variable<int>(repeatMonthDay);
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_important'] = Variable<bool>(isImportant);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      petId: Value(petId),
      reminderType: Value(reminderType),
      title: Value(title),
      scheduledAt: Value(scheduledAt),
      repeatKind: Value(repeatKind),
      repeatIntervalDays: repeatIntervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatIntervalDays),
      repeatWeekdaysMask: repeatWeekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatWeekdaysMask),
      repeatMonthDay: repeatMonthDay == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatMonthDay),
      isEnabled: Value(isEnabled),
      isPinned: Value(isPinned),
      isImportant: Value(isImportant),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      reminderType: serializer.fromJson<String>(json['reminderType']),
      title: serializer.fromJson<String>(json['title']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      repeatKind: serializer.fromJson<String>(json['repeatKind']),
      repeatIntervalDays: serializer.fromJson<int?>(json['repeatIntervalDays']),
      repeatWeekdaysMask: serializer.fromJson<int?>(json['repeatWeekdaysMask']),
      repeatMonthDay: serializer.fromJson<int?>(json['repeatMonthDay']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isImportant: serializer.fromJson<bool>(json['isImportant']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'reminderType': serializer.toJson<String>(reminderType),
      'title': serializer.toJson<String>(title),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'repeatKind': serializer.toJson<String>(repeatKind),
      'repeatIntervalDays': serializer.toJson<int?>(repeatIntervalDays),
      'repeatWeekdaysMask': serializer.toJson<int?>(repeatWeekdaysMask),
      'repeatMonthDay': serializer.toJson<int?>(repeatMonthDay),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isImportant': serializer.toJson<bool>(isImportant),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ReminderRow copyWith({
    String? id,
    String? petId,
    String? reminderType,
    String? title,
    DateTime? scheduledAt,
    String? repeatKind,
    Value<int?> repeatIntervalDays = const Value.absent(),
    Value<int?> repeatWeekdaysMask = const Value.absent(),
    Value<int?> repeatMonthDay = const Value.absent(),
    bool? isEnabled,
    bool? isPinned,
    bool? isImportant,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ReminderRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    reminderType: reminderType ?? this.reminderType,
    title: title ?? this.title,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    repeatKind: repeatKind ?? this.repeatKind,
    repeatIntervalDays: repeatIntervalDays.present
        ? repeatIntervalDays.value
        : this.repeatIntervalDays,
    repeatWeekdaysMask: repeatWeekdaysMask.present
        ? repeatWeekdaysMask.value
        : this.repeatWeekdaysMask,
    repeatMonthDay: repeatMonthDay.present
        ? repeatMonthDay.value
        : this.repeatMonthDay,
    isEnabled: isEnabled ?? this.isEnabled,
    isPinned: isPinned ?? this.isPinned,
    isImportant: isImportant ?? this.isImportant,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      reminderType: data.reminderType.present
          ? data.reminderType.value
          : this.reminderType,
      title: data.title.present ? data.title.value : this.title,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      repeatKind: data.repeatKind.present
          ? data.repeatKind.value
          : this.repeatKind,
      repeatIntervalDays: data.repeatIntervalDays.present
          ? data.repeatIntervalDays.value
          : this.repeatIntervalDays,
      repeatWeekdaysMask: data.repeatWeekdaysMask.present
          ? data.repeatWeekdaysMask.value
          : this.repeatWeekdaysMask,
      repeatMonthDay: data.repeatMonthDay.present
          ? data.repeatMonthDay.value
          : this.repeatMonthDay,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isImportant: data.isImportant.present
          ? data.isImportant.value
          : this.isImportant,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('reminderType: $reminderType, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('repeatKind: $repeatKind, ')
          ..write('repeatIntervalDays: $repeatIntervalDays, ')
          ..write('repeatWeekdaysMask: $repeatWeekdaysMask, ')
          ..write('repeatMonthDay: $repeatMonthDay, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isPinned: $isPinned, ')
          ..write('isImportant: $isImportant, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    reminderType,
    title,
    scheduledAt,
    repeatKind,
    repeatIntervalDays,
    repeatWeekdaysMask,
    repeatMonthDay,
    isEnabled,
    isPinned,
    isImportant,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.reminderType == this.reminderType &&
          other.title == this.title &&
          other.scheduledAt == this.scheduledAt &&
          other.repeatKind == this.repeatKind &&
          other.repeatIntervalDays == this.repeatIntervalDays &&
          other.repeatWeekdaysMask == this.repeatWeekdaysMask &&
          other.repeatMonthDay == this.repeatMonthDay &&
          other.isEnabled == this.isEnabled &&
          other.isPinned == this.isPinned &&
          other.isImportant == this.isImportant &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> reminderType;
  final Value<String> title;
  final Value<DateTime> scheduledAt;
  final Value<String> repeatKind;
  final Value<int?> repeatIntervalDays;
  final Value<int?> repeatWeekdaysMask;
  final Value<int?> repeatMonthDay;
  final Value<bool> isEnabled;
  final Value<bool> isPinned;
  final Value<bool> isImportant;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.reminderType = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.repeatKind = const Value.absent(),
    this.repeatIntervalDays = const Value.absent(),
    this.repeatWeekdaysMask = const Value.absent(),
    this.repeatMonthDay = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isImportant = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required String petId,
    required String reminderType,
    required String title,
    required DateTime scheduledAt,
    this.repeatKind = const Value.absent(),
    this.repeatIntervalDays = const Value.absent(),
    this.repeatWeekdaysMask = const Value.absent(),
    this.repeatMonthDay = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isImportant = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       reminderType = Value(reminderType),
       title = Value(title),
       scheduledAt = Value(scheduledAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ReminderRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? reminderType,
    Expression<String>? title,
    Expression<DateTime>? scheduledAt,
    Expression<String>? repeatKind,
    Expression<int>? repeatIntervalDays,
    Expression<int>? repeatWeekdaysMask,
    Expression<int>? repeatMonthDay,
    Expression<bool>? isEnabled,
    Expression<bool>? isPinned,
    Expression<bool>? isImportant,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (reminderType != null) 'reminder_type': reminderType,
      if (title != null) 'title': title,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (repeatKind != null) 'repeat_kind': repeatKind,
      if (repeatIntervalDays != null)
        'repeat_interval_days': repeatIntervalDays,
      if (repeatWeekdaysMask != null)
        'repeat_weekdays_mask': repeatWeekdaysMask,
      if (repeatMonthDay != null) 'repeat_month_day': repeatMonthDay,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isImportant != null) 'is_important': isImportant,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? reminderType,
    Value<String>? title,
    Value<DateTime>? scheduledAt,
    Value<String>? repeatKind,
    Value<int?>? repeatIntervalDays,
    Value<int?>? repeatWeekdaysMask,
    Value<int?>? repeatMonthDay,
    Value<bool>? isEnabled,
    Value<bool>? isPinned,
    Value<bool>? isImportant,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      reminderType: reminderType ?? this.reminderType,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      repeatKind: repeatKind ?? this.repeatKind,
      repeatIntervalDays: repeatIntervalDays ?? this.repeatIntervalDays,
      repeatWeekdaysMask: repeatWeekdaysMask ?? this.repeatWeekdaysMask,
      repeatMonthDay: repeatMonthDay ?? this.repeatMonthDay,
      isEnabled: isEnabled ?? this.isEnabled,
      isPinned: isPinned ?? this.isPinned,
      isImportant: isImportant ?? this.isImportant,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (reminderType.present) {
      map['reminder_type'] = Variable<String>(reminderType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (repeatKind.present) {
      map['repeat_kind'] = Variable<String>(repeatKind.value);
    }
    if (repeatIntervalDays.present) {
      map['repeat_interval_days'] = Variable<int>(repeatIntervalDays.value);
    }
    if (repeatWeekdaysMask.present) {
      map['repeat_weekdays_mask'] = Variable<int>(repeatWeekdaysMask.value);
    }
    if (repeatMonthDay.present) {
      map['repeat_month_day'] = Variable<int>(repeatMonthDay.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isImportant.present) {
      map['is_important'] = Variable<bool>(isImportant.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('reminderType: $reminderType, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('repeatKind: $repeatKind, ')
          ..write('repeatIntervalDays: $repeatIntervalDays, ')
          ..write('repeatWeekdaysMask: $repeatWeekdaysMask, ')
          ..write('repeatMonthDay: $repeatMonthDay, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isPinned: $isPinned, ')
          ..write('isImportant: $isImportant, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareTasksTable extends CareTasks
    with TableInfo<$CareTasksTable, CareTaskRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _taskTypeMeta = const VerificationMeta(
    'taskType',
  );
  @override
  late final GeneratedColumn<String> taskType = GeneratedColumn<String>(
    'task_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (task_type IN (\'feeding\',\'drinking\',\'elimination_observation\',\'deworming\',\'medication\',\'walk\',\'weight\',\'cage_cleaning\',\'health_observation\',\'water_temperature\',\'water_quality\',\'water_change\',\'temperature\',\'humidity\',\'lighting_check\',\'activity_observation\',\'custom\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 100)',
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta(
    'scheduledAt',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatKindMeta = const VerificationMeta(
    'repeatKind',
  );
  @override
  late final GeneratedColumn<String> repeatKind = GeneratedColumn<String>(
    'repeat_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('once'),
  );
  static const VerificationMeta _repeatIntervalDaysMeta =
      const VerificationMeta('repeatIntervalDays');
  @override
  late final GeneratedColumn<int> repeatIntervalDays = GeneratedColumn<int>(
    'repeat_interval_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatWeekdaysMaskMeta =
      const VerificationMeta('repeatWeekdaysMask');
  @override
  late final GeneratedColumn<int> repeatWeekdaysMask = GeneratedColumn<int>(
    'repeat_weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repeatMonthDayMeta = const VerificationMeta(
    'repeatMonthDay',
  );
  @override
  late final GeneratedColumn<int> repeatMonthDay = GeneratedColumn<int>(
    'repeat_month_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'pending\' CHECK (status IN (\'pending\',\'completed\',\'skipped\',\'cancelled\'))',
    defaultValue: const CustomExpression('\'pending\''),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<String> priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'normal\' CHECK (priority IN (\'low\',\'normal\',\'high\'))',
    defaultValue: const CustomExpression('\'normal\''),
  );
  static const VerificationMeta _sourceReminderIdMeta = const VerificationMeta(
    'sourceReminderId',
  );
  @override
  late final GeneratedColumn<String> sourceReminderId = GeneratedColumn<String>(
    'source_reminder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _generatedRecordTypeMeta =
      const VerificationMeta('generatedRecordType');
  @override
  late final GeneratedColumn<String> generatedRecordType =
      GeneratedColumn<String>(
        'generated_record_type',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _skipReasonMeta = const VerificationMeta(
    'skipReason',
  );
  @override
  late final GeneratedColumn<String> skipReason = GeneratedColumn<String>(
    'skip_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedByLocalActorIdMeta =
      const VerificationMeta('resolvedByLocalActorId');
  @override
  late final GeneratedColumn<String> resolvedByLocalActorId =
      GeneratedColumn<String>(
        'resolved_by_local_actor_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _resolvedAtMeta = const VerificationMeta(
    'resolvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> resolvedAt = GeneratedColumn<DateTime>(
    'resolved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    petId,
    taskType,
    title,
    scheduledAt,
    dueAt,
    repeatKind,
    repeatIntervalDays,
    repeatWeekdaysMask,
    repeatMonthDay,
    status,
    priority,
    sourceReminderId,
    generatedRecordType,
    skipReason,
    resolvedByLocalActorId,
    resolvedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareTaskRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('task_type')) {
      context.handle(
        _taskTypeMeta,
        taskType.isAcceptableOrUnknown(data['task_type']!, _taskTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_taskTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(
          data['scheduled_at']!,
          _scheduledAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('repeat_kind')) {
      context.handle(
        _repeatKindMeta,
        repeatKind.isAcceptableOrUnknown(data['repeat_kind']!, _repeatKindMeta),
      );
    }
    if (data.containsKey('repeat_interval_days')) {
      context.handle(
        _repeatIntervalDaysMeta,
        repeatIntervalDays.isAcceptableOrUnknown(
          data['repeat_interval_days']!,
          _repeatIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('repeat_weekdays_mask')) {
      context.handle(
        _repeatWeekdaysMaskMeta,
        repeatWeekdaysMask.isAcceptableOrUnknown(
          data['repeat_weekdays_mask']!,
          _repeatWeekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('repeat_month_day')) {
      context.handle(
        _repeatMonthDayMeta,
        repeatMonthDay.isAcceptableOrUnknown(
          data['repeat_month_day']!,
          _repeatMonthDayMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('source_reminder_id')) {
      context.handle(
        _sourceReminderIdMeta,
        sourceReminderId.isAcceptableOrUnknown(
          data['source_reminder_id']!,
          _sourceReminderIdMeta,
        ),
      );
    }
    if (data.containsKey('generated_record_type')) {
      context.handle(
        _generatedRecordTypeMeta,
        generatedRecordType.isAcceptableOrUnknown(
          data['generated_record_type']!,
          _generatedRecordTypeMeta,
        ),
      );
    }
    if (data.containsKey('skip_reason')) {
      context.handle(
        _skipReasonMeta,
        skipReason.isAcceptableOrUnknown(data['skip_reason']!, _skipReasonMeta),
      );
    }
    if (data.containsKey('resolved_by_local_actor_id')) {
      context.handle(
        _resolvedByLocalActorIdMeta,
        resolvedByLocalActorId.isAcceptableOrUnknown(
          data['resolved_by_local_actor_id']!,
          _resolvedByLocalActorIdMeta,
        ),
      );
    }
    if (data.containsKey('resolved_at')) {
      context.handle(
        _resolvedAtMeta,
        resolvedAt.isAcceptableOrUnknown(data['resolved_at']!, _resolvedAtMeta),
      );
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, petId},
  ];
  @override
  CareTaskRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareTaskRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      taskType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      repeatKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repeat_kind'],
      )!,
      repeatIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_interval_days'],
      ),
      repeatWeekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_weekdays_mask'],
      ),
      repeatMonthDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_month_day'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}priority'],
      )!,
      sourceReminderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_reminder_id'],
      ),
      generatedRecordType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generated_record_type'],
      ),
      skipReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skip_reason'],
      ),
      resolvedByLocalActorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_by_local_actor_id'],
      ),
      resolvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}resolved_at'],
      ),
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
  $CareTasksTable createAlias(String alias) {
    return $CareTasksTable(attachedDatabase, alias);
  }
}

class CareTaskRow extends DataClass implements Insertable<CareTaskRow> {
  final String id;
  final String petId;
  final String taskType;
  final String title;
  final DateTime scheduledAt;
  final DateTime? dueAt;
  final String repeatKind;
  final int? repeatIntervalDays;
  final int? repeatWeekdaysMask;
  final int? repeatMonthDay;
  final String status;
  final String priority;
  final String? sourceReminderId;
  final String? generatedRecordType;
  final String? skipReason;
  final String? resolvedByLocalActorId;
  final DateTime? resolvedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CareTaskRow({
    required this.id,
    required this.petId,
    required this.taskType,
    required this.title,
    required this.scheduledAt,
    this.dueAt,
    required this.repeatKind,
    this.repeatIntervalDays,
    this.repeatWeekdaysMask,
    this.repeatMonthDay,
    required this.status,
    required this.priority,
    this.sourceReminderId,
    this.generatedRecordType,
    this.skipReason,
    this.resolvedByLocalActorId,
    this.resolvedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pet_id'] = Variable<String>(petId);
    map['task_type'] = Variable<String>(taskType);
    map['title'] = Variable<String>(title);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    map['repeat_kind'] = Variable<String>(repeatKind);
    if (!nullToAbsent || repeatIntervalDays != null) {
      map['repeat_interval_days'] = Variable<int>(repeatIntervalDays);
    }
    if (!nullToAbsent || repeatWeekdaysMask != null) {
      map['repeat_weekdays_mask'] = Variable<int>(repeatWeekdaysMask);
    }
    if (!nullToAbsent || repeatMonthDay != null) {
      map['repeat_month_day'] = Variable<int>(repeatMonthDay);
    }
    map['status'] = Variable<String>(status);
    map['priority'] = Variable<String>(priority);
    if (!nullToAbsent || sourceReminderId != null) {
      map['source_reminder_id'] = Variable<String>(sourceReminderId);
    }
    if (!nullToAbsent || generatedRecordType != null) {
      map['generated_record_type'] = Variable<String>(generatedRecordType);
    }
    if (!nullToAbsent || skipReason != null) {
      map['skip_reason'] = Variable<String>(skipReason);
    }
    if (!nullToAbsent || resolvedByLocalActorId != null) {
      map['resolved_by_local_actor_id'] = Variable<String>(
        resolvedByLocalActorId,
      );
    }
    if (!nullToAbsent || resolvedAt != null) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CareTasksCompanion toCompanion(bool nullToAbsent) {
    return CareTasksCompanion(
      id: Value(id),
      petId: Value(petId),
      taskType: Value(taskType),
      title: Value(title),
      scheduledAt: Value(scheduledAt),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      repeatKind: Value(repeatKind),
      repeatIntervalDays: repeatIntervalDays == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatIntervalDays),
      repeatWeekdaysMask: repeatWeekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatWeekdaysMask),
      repeatMonthDay: repeatMonthDay == null && nullToAbsent
          ? const Value.absent()
          : Value(repeatMonthDay),
      status: Value(status),
      priority: Value(priority),
      sourceReminderId: sourceReminderId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceReminderId),
      generatedRecordType: generatedRecordType == null && nullToAbsent
          ? const Value.absent()
          : Value(generatedRecordType),
      skipReason: skipReason == null && nullToAbsent
          ? const Value.absent()
          : Value(skipReason),
      resolvedByLocalActorId: resolvedByLocalActorId == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedByLocalActorId),
      resolvedAt: resolvedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CareTaskRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareTaskRow(
      id: serializer.fromJson<String>(json['id']),
      petId: serializer.fromJson<String>(json['petId']),
      taskType: serializer.fromJson<String>(json['taskType']),
      title: serializer.fromJson<String>(json['title']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      repeatKind: serializer.fromJson<String>(json['repeatKind']),
      repeatIntervalDays: serializer.fromJson<int?>(json['repeatIntervalDays']),
      repeatWeekdaysMask: serializer.fromJson<int?>(json['repeatWeekdaysMask']),
      repeatMonthDay: serializer.fromJson<int?>(json['repeatMonthDay']),
      status: serializer.fromJson<String>(json['status']),
      priority: serializer.fromJson<String>(json['priority']),
      sourceReminderId: serializer.fromJson<String?>(json['sourceReminderId']),
      generatedRecordType: serializer.fromJson<String?>(
        json['generatedRecordType'],
      ),
      skipReason: serializer.fromJson<String?>(json['skipReason']),
      resolvedByLocalActorId: serializer.fromJson<String?>(
        json['resolvedByLocalActorId'],
      ),
      resolvedAt: serializer.fromJson<DateTime?>(json['resolvedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'petId': serializer.toJson<String>(petId),
      'taskType': serializer.toJson<String>(taskType),
      'title': serializer.toJson<String>(title),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'repeatKind': serializer.toJson<String>(repeatKind),
      'repeatIntervalDays': serializer.toJson<int?>(repeatIntervalDays),
      'repeatWeekdaysMask': serializer.toJson<int?>(repeatWeekdaysMask),
      'repeatMonthDay': serializer.toJson<int?>(repeatMonthDay),
      'status': serializer.toJson<String>(status),
      'priority': serializer.toJson<String>(priority),
      'sourceReminderId': serializer.toJson<String?>(sourceReminderId),
      'generatedRecordType': serializer.toJson<String?>(generatedRecordType),
      'skipReason': serializer.toJson<String?>(skipReason),
      'resolvedByLocalActorId': serializer.toJson<String?>(
        resolvedByLocalActorId,
      ),
      'resolvedAt': serializer.toJson<DateTime?>(resolvedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CareTaskRow copyWith({
    String? id,
    String? petId,
    String? taskType,
    String? title,
    DateTime? scheduledAt,
    Value<DateTime?> dueAt = const Value.absent(),
    String? repeatKind,
    Value<int?> repeatIntervalDays = const Value.absent(),
    Value<int?> repeatWeekdaysMask = const Value.absent(),
    Value<int?> repeatMonthDay = const Value.absent(),
    String? status,
    String? priority,
    Value<String?> sourceReminderId = const Value.absent(),
    Value<String?> generatedRecordType = const Value.absent(),
    Value<String?> skipReason = const Value.absent(),
    Value<String?> resolvedByLocalActorId = const Value.absent(),
    Value<DateTime?> resolvedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CareTaskRow(
    id: id ?? this.id,
    petId: petId ?? this.petId,
    taskType: taskType ?? this.taskType,
    title: title ?? this.title,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    repeatKind: repeatKind ?? this.repeatKind,
    repeatIntervalDays: repeatIntervalDays.present
        ? repeatIntervalDays.value
        : this.repeatIntervalDays,
    repeatWeekdaysMask: repeatWeekdaysMask.present
        ? repeatWeekdaysMask.value
        : this.repeatWeekdaysMask,
    repeatMonthDay: repeatMonthDay.present
        ? repeatMonthDay.value
        : this.repeatMonthDay,
    status: status ?? this.status,
    priority: priority ?? this.priority,
    sourceReminderId: sourceReminderId.present
        ? sourceReminderId.value
        : this.sourceReminderId,
    generatedRecordType: generatedRecordType.present
        ? generatedRecordType.value
        : this.generatedRecordType,
    skipReason: skipReason.present ? skipReason.value : this.skipReason,
    resolvedByLocalActorId: resolvedByLocalActorId.present
        ? resolvedByLocalActorId.value
        : this.resolvedByLocalActorId,
    resolvedAt: resolvedAt.present ? resolvedAt.value : this.resolvedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CareTaskRow copyWithCompanion(CareTasksCompanion data) {
    return CareTaskRow(
      id: data.id.present ? data.id.value : this.id,
      petId: data.petId.present ? data.petId.value : this.petId,
      taskType: data.taskType.present ? data.taskType.value : this.taskType,
      title: data.title.present ? data.title.value : this.title,
      scheduledAt: data.scheduledAt.present
          ? data.scheduledAt.value
          : this.scheduledAt,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      repeatKind: data.repeatKind.present
          ? data.repeatKind.value
          : this.repeatKind,
      repeatIntervalDays: data.repeatIntervalDays.present
          ? data.repeatIntervalDays.value
          : this.repeatIntervalDays,
      repeatWeekdaysMask: data.repeatWeekdaysMask.present
          ? data.repeatWeekdaysMask.value
          : this.repeatWeekdaysMask,
      repeatMonthDay: data.repeatMonthDay.present
          ? data.repeatMonthDay.value
          : this.repeatMonthDay,
      status: data.status.present ? data.status.value : this.status,
      priority: data.priority.present ? data.priority.value : this.priority,
      sourceReminderId: data.sourceReminderId.present
          ? data.sourceReminderId.value
          : this.sourceReminderId,
      generatedRecordType: data.generatedRecordType.present
          ? data.generatedRecordType.value
          : this.generatedRecordType,
      skipReason: data.skipReason.present
          ? data.skipReason.value
          : this.skipReason,
      resolvedByLocalActorId: data.resolvedByLocalActorId.present
          ? data.resolvedByLocalActorId.value
          : this.resolvedByLocalActorId,
      resolvedAt: data.resolvedAt.present
          ? data.resolvedAt.value
          : this.resolvedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareTaskRow(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('taskType: $taskType, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('repeatKind: $repeatKind, ')
          ..write('repeatIntervalDays: $repeatIntervalDays, ')
          ..write('repeatWeekdaysMask: $repeatWeekdaysMask, ')
          ..write('repeatMonthDay: $repeatMonthDay, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('sourceReminderId: $sourceReminderId, ')
          ..write('generatedRecordType: $generatedRecordType, ')
          ..write('skipReason: $skipReason, ')
          ..write('resolvedByLocalActorId: $resolvedByLocalActorId, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    petId,
    taskType,
    title,
    scheduledAt,
    dueAt,
    repeatKind,
    repeatIntervalDays,
    repeatWeekdaysMask,
    repeatMonthDay,
    status,
    priority,
    sourceReminderId,
    generatedRecordType,
    skipReason,
    resolvedByLocalActorId,
    resolvedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareTaskRow &&
          other.id == this.id &&
          other.petId == this.petId &&
          other.taskType == this.taskType &&
          other.title == this.title &&
          other.scheduledAt == this.scheduledAt &&
          other.dueAt == this.dueAt &&
          other.repeatKind == this.repeatKind &&
          other.repeatIntervalDays == this.repeatIntervalDays &&
          other.repeatWeekdaysMask == this.repeatWeekdaysMask &&
          other.repeatMonthDay == this.repeatMonthDay &&
          other.status == this.status &&
          other.priority == this.priority &&
          other.sourceReminderId == this.sourceReminderId &&
          other.generatedRecordType == this.generatedRecordType &&
          other.skipReason == this.skipReason &&
          other.resolvedByLocalActorId == this.resolvedByLocalActorId &&
          other.resolvedAt == this.resolvedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CareTasksCompanion extends UpdateCompanion<CareTaskRow> {
  final Value<String> id;
  final Value<String> petId;
  final Value<String> taskType;
  final Value<String> title;
  final Value<DateTime> scheduledAt;
  final Value<DateTime?> dueAt;
  final Value<String> repeatKind;
  final Value<int?> repeatIntervalDays;
  final Value<int?> repeatWeekdaysMask;
  final Value<int?> repeatMonthDay;
  final Value<String> status;
  final Value<String> priority;
  final Value<String?> sourceReminderId;
  final Value<String?> generatedRecordType;
  final Value<String?> skipReason;
  final Value<String?> resolvedByLocalActorId;
  final Value<DateTime?> resolvedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CareTasksCompanion({
    this.id = const Value.absent(),
    this.petId = const Value.absent(),
    this.taskType = const Value.absent(),
    this.title = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.repeatKind = const Value.absent(),
    this.repeatIntervalDays = const Value.absent(),
    this.repeatWeekdaysMask = const Value.absent(),
    this.repeatMonthDay = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.sourceReminderId = const Value.absent(),
    this.generatedRecordType = const Value.absent(),
    this.skipReason = const Value.absent(),
    this.resolvedByLocalActorId = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareTasksCompanion.insert({
    required String id,
    required String petId,
    required String taskType,
    required String title,
    required DateTime scheduledAt,
    this.dueAt = const Value.absent(),
    this.repeatKind = const Value.absent(),
    this.repeatIntervalDays = const Value.absent(),
    this.repeatWeekdaysMask = const Value.absent(),
    this.repeatMonthDay = const Value.absent(),
    this.status = const Value.absent(),
    this.priority = const Value.absent(),
    this.sourceReminderId = const Value.absent(),
    this.generatedRecordType = const Value.absent(),
    this.skipReason = const Value.absent(),
    this.resolvedByLocalActorId = const Value.absent(),
    this.resolvedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       petId = Value(petId),
       taskType = Value(taskType),
       title = Value(title),
       scheduledAt = Value(scheduledAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CareTaskRow> custom({
    Expression<String>? id,
    Expression<String>? petId,
    Expression<String>? taskType,
    Expression<String>? title,
    Expression<DateTime>? scheduledAt,
    Expression<DateTime>? dueAt,
    Expression<String>? repeatKind,
    Expression<int>? repeatIntervalDays,
    Expression<int>? repeatWeekdaysMask,
    Expression<int>? repeatMonthDay,
    Expression<String>? status,
    Expression<String>? priority,
    Expression<String>? sourceReminderId,
    Expression<String>? generatedRecordType,
    Expression<String>? skipReason,
    Expression<String>? resolvedByLocalActorId,
    Expression<DateTime>? resolvedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (petId != null) 'pet_id': petId,
      if (taskType != null) 'task_type': taskType,
      if (title != null) 'title': title,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (dueAt != null) 'due_at': dueAt,
      if (repeatKind != null) 'repeat_kind': repeatKind,
      if (repeatIntervalDays != null)
        'repeat_interval_days': repeatIntervalDays,
      if (repeatWeekdaysMask != null)
        'repeat_weekdays_mask': repeatWeekdaysMask,
      if (repeatMonthDay != null) 'repeat_month_day': repeatMonthDay,
      if (status != null) 'status': status,
      if (priority != null) 'priority': priority,
      if (sourceReminderId != null) 'source_reminder_id': sourceReminderId,
      if (generatedRecordType != null)
        'generated_record_type': generatedRecordType,
      if (skipReason != null) 'skip_reason': skipReason,
      if (resolvedByLocalActorId != null)
        'resolved_by_local_actor_id': resolvedByLocalActorId,
      if (resolvedAt != null) 'resolved_at': resolvedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareTasksCompanion copyWith({
    Value<String>? id,
    Value<String>? petId,
    Value<String>? taskType,
    Value<String>? title,
    Value<DateTime>? scheduledAt,
    Value<DateTime?>? dueAt,
    Value<String>? repeatKind,
    Value<int?>? repeatIntervalDays,
    Value<int?>? repeatWeekdaysMask,
    Value<int?>? repeatMonthDay,
    Value<String>? status,
    Value<String>? priority,
    Value<String?>? sourceReminderId,
    Value<String?>? generatedRecordType,
    Value<String?>? skipReason,
    Value<String?>? resolvedByLocalActorId,
    Value<DateTime?>? resolvedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CareTasksCompanion(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      taskType: taskType ?? this.taskType,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      dueAt: dueAt ?? this.dueAt,
      repeatKind: repeatKind ?? this.repeatKind,
      repeatIntervalDays: repeatIntervalDays ?? this.repeatIntervalDays,
      repeatWeekdaysMask: repeatWeekdaysMask ?? this.repeatWeekdaysMask,
      repeatMonthDay: repeatMonthDay ?? this.repeatMonthDay,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      sourceReminderId: sourceReminderId ?? this.sourceReminderId,
      generatedRecordType: generatedRecordType ?? this.generatedRecordType,
      skipReason: skipReason ?? this.skipReason,
      resolvedByLocalActorId:
          resolvedByLocalActorId ?? this.resolvedByLocalActorId,
      resolvedAt: resolvedAt ?? this.resolvedAt,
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
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (taskType.present) {
      map['task_type'] = Variable<String>(taskType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (repeatKind.present) {
      map['repeat_kind'] = Variable<String>(repeatKind.value);
    }
    if (repeatIntervalDays.present) {
      map['repeat_interval_days'] = Variable<int>(repeatIntervalDays.value);
    }
    if (repeatWeekdaysMask.present) {
      map['repeat_weekdays_mask'] = Variable<int>(repeatWeekdaysMask.value);
    }
    if (repeatMonthDay.present) {
      map['repeat_month_day'] = Variable<int>(repeatMonthDay.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(priority.value);
    }
    if (sourceReminderId.present) {
      map['source_reminder_id'] = Variable<String>(sourceReminderId.value);
    }
    if (generatedRecordType.present) {
      map['generated_record_type'] = Variable<String>(
        generatedRecordType.value,
      );
    }
    if (skipReason.present) {
      map['skip_reason'] = Variable<String>(skipReason.value);
    }
    if (resolvedByLocalActorId.present) {
      map['resolved_by_local_actor_id'] = Variable<String>(
        resolvedByLocalActorId.value,
      );
    }
    if (resolvedAt.present) {
      map['resolved_at'] = Variable<DateTime>(resolvedAt.value);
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
    return (StringBuffer('CareTasksCompanion(')
          ..write('id: $id, ')
          ..write('petId: $petId, ')
          ..write('taskType: $taskType, ')
          ..write('title: $title, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('repeatKind: $repeatKind, ')
          ..write('repeatIntervalDays: $repeatIntervalDays, ')
          ..write('repeatWeekdaysMask: $repeatWeekdaysMask, ')
          ..write('repeatMonthDay: $repeatMonthDay, ')
          ..write('status: $status, ')
          ..write('priority: $priority, ')
          ..write('sourceReminderId: $sourceReminderId, ')
          ..write('generatedRecordType: $generatedRecordType, ')
          ..write('skipReason: $skipReason, ')
          ..write('resolvedByLocalActorId: $resolvedByLocalActorId, ')
          ..write('resolvedAt: $resolvedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CareCompletionsTable extends CareCompletions
    with TableInfo<$CareCompletionsTable, CareCompletionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CareCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _petIdMeta = const VerificationMeta('petId');
  @override
  late final GeneratedColumn<String> petId = GeneratedColumn<String>(
    'pet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _completedByLocalActorIdMeta =
      const VerificationMeta('completedByLocalActorId');
  @override
  late final GeneratedColumn<String> completedByLocalActorId =
      GeneratedColumn<String>(
        'completed_by_local_actor_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints:
            'NOT NULL CHECK (length(trim(completed_by_local_actor_id)) > 0)',
      );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedRecordIdMeta = const VerificationMeta(
    'linkedRecordId',
  );
  @override
  late final GeneratedColumn<String> linkedRecordId = GeneratedColumn<String>(
    'linked_record_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overrideReasonMeta = const VerificationMeta(
    'overrideReason',
  );
  @override
  late final GeneratedColumn<String> overrideReason = GeneratedColumn<String>(
    'override_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(idempotency_key)) > 0)',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    taskId,
    petId,
    completedByLocalActorId,
    completedAt,
    note,
    linkedRecordId,
    overrideReason,
    idempotencyKey,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'care_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CareCompletionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('pet_id')) {
      context.handle(
        _petIdMeta,
        petId.isAcceptableOrUnknown(data['pet_id']!, _petIdMeta),
      );
    } else if (isInserting) {
      context.missing(_petIdMeta);
    }
    if (data.containsKey('completed_by_local_actor_id')) {
      context.handle(
        _completedByLocalActorIdMeta,
        completedByLocalActorId.isAcceptableOrUnknown(
          data['completed_by_local_actor_id']!,
          _completedByLocalActorIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedByLocalActorIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('linked_record_id')) {
      context.handle(
        _linkedRecordIdMeta,
        linkedRecordId.isAcceptableOrUnknown(
          data['linked_record_id']!,
          _linkedRecordIdMeta,
        ),
      );
    }
    if (data.containsKey('override_reason')) {
      context.handle(
        _overrideReasonMeta,
        overrideReason.isAcceptableOrUnknown(
          data['override_reason']!,
          _overrideReasonMeta,
        ),
      );
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CareCompletionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CareCompletionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      petId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pet_id'],
      )!,
      completedByLocalActorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_by_local_actor_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      linkedRecordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_record_id'],
      ),
      overrideReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}override_reason'],
      ),
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CareCompletionsTable createAlias(String alias) {
    return $CareCompletionsTable(attachedDatabase, alias);
  }
}

class CareCompletionRow extends DataClass
    implements Insertable<CareCompletionRow> {
  final String id;
  final String taskId;
  final String petId;
  final String completedByLocalActorId;
  final DateTime completedAt;
  final String? note;
  final String? linkedRecordId;
  final String? overrideReason;
  final String idempotencyKey;
  final DateTime createdAt;
  const CareCompletionRow({
    required this.id,
    required this.taskId,
    required this.petId,
    required this.completedByLocalActorId,
    required this.completedAt,
    this.note,
    this.linkedRecordId,
    this.overrideReason,
    required this.idempotencyKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['task_id'] = Variable<String>(taskId);
    map['pet_id'] = Variable<String>(petId);
    map['completed_by_local_actor_id'] = Variable<String>(
      completedByLocalActorId,
    );
    map['completed_at'] = Variable<DateTime>(completedAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || linkedRecordId != null) {
      map['linked_record_id'] = Variable<String>(linkedRecordId);
    }
    if (!nullToAbsent || overrideReason != null) {
      map['override_reason'] = Variable<String>(overrideReason);
    }
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CareCompletionsCompanion toCompanion(bool nullToAbsent) {
    return CareCompletionsCompanion(
      id: Value(id),
      taskId: Value(taskId),
      petId: Value(petId),
      completedByLocalActorId: Value(completedByLocalActorId),
      completedAt: Value(completedAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      linkedRecordId: linkedRecordId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedRecordId),
      overrideReason: overrideReason == null && nullToAbsent
          ? const Value.absent()
          : Value(overrideReason),
      idempotencyKey: Value(idempotencyKey),
      createdAt: Value(createdAt),
    );
  }

  factory CareCompletionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CareCompletionRow(
      id: serializer.fromJson<String>(json['id']),
      taskId: serializer.fromJson<String>(json['taskId']),
      petId: serializer.fromJson<String>(json['petId']),
      completedByLocalActorId: serializer.fromJson<String>(
        json['completedByLocalActorId'],
      ),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      note: serializer.fromJson<String?>(json['note']),
      linkedRecordId: serializer.fromJson<String?>(json['linkedRecordId']),
      overrideReason: serializer.fromJson<String?>(json['overrideReason']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'taskId': serializer.toJson<String>(taskId),
      'petId': serializer.toJson<String>(petId),
      'completedByLocalActorId': serializer.toJson<String>(
        completedByLocalActorId,
      ),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'note': serializer.toJson<String?>(note),
      'linkedRecordId': serializer.toJson<String?>(linkedRecordId),
      'overrideReason': serializer.toJson<String?>(overrideReason),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CareCompletionRow copyWith({
    String? id,
    String? taskId,
    String? petId,
    String? completedByLocalActorId,
    DateTime? completedAt,
    Value<String?> note = const Value.absent(),
    Value<String?> linkedRecordId = const Value.absent(),
    Value<String?> overrideReason = const Value.absent(),
    String? idempotencyKey,
    DateTime? createdAt,
  }) => CareCompletionRow(
    id: id ?? this.id,
    taskId: taskId ?? this.taskId,
    petId: petId ?? this.petId,
    completedByLocalActorId:
        completedByLocalActorId ?? this.completedByLocalActorId,
    completedAt: completedAt ?? this.completedAt,
    note: note.present ? note.value : this.note,
    linkedRecordId: linkedRecordId.present
        ? linkedRecordId.value
        : this.linkedRecordId,
    overrideReason: overrideReason.present
        ? overrideReason.value
        : this.overrideReason,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    createdAt: createdAt ?? this.createdAt,
  );
  CareCompletionRow copyWithCompanion(CareCompletionsCompanion data) {
    return CareCompletionRow(
      id: data.id.present ? data.id.value : this.id,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      petId: data.petId.present ? data.petId.value : this.petId,
      completedByLocalActorId: data.completedByLocalActorId.present
          ? data.completedByLocalActorId.value
          : this.completedByLocalActorId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      note: data.note.present ? data.note.value : this.note,
      linkedRecordId: data.linkedRecordId.present
          ? data.linkedRecordId.value
          : this.linkedRecordId,
      overrideReason: data.overrideReason.present
          ? data.overrideReason.value
          : this.overrideReason,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CareCompletionRow(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('petId: $petId, ')
          ..write('completedByLocalActorId: $completedByLocalActorId, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note, ')
          ..write('linkedRecordId: $linkedRecordId, ')
          ..write('overrideReason: $overrideReason, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    taskId,
    petId,
    completedByLocalActorId,
    completedAt,
    note,
    linkedRecordId,
    overrideReason,
    idempotencyKey,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CareCompletionRow &&
          other.id == this.id &&
          other.taskId == this.taskId &&
          other.petId == this.petId &&
          other.completedByLocalActorId == this.completedByLocalActorId &&
          other.completedAt == this.completedAt &&
          other.note == this.note &&
          other.linkedRecordId == this.linkedRecordId &&
          other.overrideReason == this.overrideReason &&
          other.idempotencyKey == this.idempotencyKey &&
          other.createdAt == this.createdAt);
}

class CareCompletionsCompanion extends UpdateCompanion<CareCompletionRow> {
  final Value<String> id;
  final Value<String> taskId;
  final Value<String> petId;
  final Value<String> completedByLocalActorId;
  final Value<DateTime> completedAt;
  final Value<String?> note;
  final Value<String?> linkedRecordId;
  final Value<String?> overrideReason;
  final Value<String> idempotencyKey;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CareCompletionsCompanion({
    this.id = const Value.absent(),
    this.taskId = const Value.absent(),
    this.petId = const Value.absent(),
    this.completedByLocalActorId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.note = const Value.absent(),
    this.linkedRecordId = const Value.absent(),
    this.overrideReason = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CareCompletionsCompanion.insert({
    required String id,
    required String taskId,
    required String petId,
    required String completedByLocalActorId,
    required DateTime completedAt,
    this.note = const Value.absent(),
    this.linkedRecordId = const Value.absent(),
    this.overrideReason = const Value.absent(),
    required String idempotencyKey,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       taskId = Value(taskId),
       petId = Value(petId),
       completedByLocalActorId = Value(completedByLocalActorId),
       completedAt = Value(completedAt),
       idempotencyKey = Value(idempotencyKey),
       createdAt = Value(createdAt);
  static Insertable<CareCompletionRow> custom({
    Expression<String>? id,
    Expression<String>? taskId,
    Expression<String>? petId,
    Expression<String>? completedByLocalActorId,
    Expression<DateTime>? completedAt,
    Expression<String>? note,
    Expression<String>? linkedRecordId,
    Expression<String>? overrideReason,
    Expression<String>? idempotencyKey,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (taskId != null) 'task_id': taskId,
      if (petId != null) 'pet_id': petId,
      if (completedByLocalActorId != null)
        'completed_by_local_actor_id': completedByLocalActorId,
      if (completedAt != null) 'completed_at': completedAt,
      if (note != null) 'note': note,
      if (linkedRecordId != null) 'linked_record_id': linkedRecordId,
      if (overrideReason != null) 'override_reason': overrideReason,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CareCompletionsCompanion copyWith({
    Value<String>? id,
    Value<String>? taskId,
    Value<String>? petId,
    Value<String>? completedByLocalActorId,
    Value<DateTime>? completedAt,
    Value<String?>? note,
    Value<String?>? linkedRecordId,
    Value<String?>? overrideReason,
    Value<String>? idempotencyKey,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CareCompletionsCompanion(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      petId: petId ?? this.petId,
      completedByLocalActorId:
          completedByLocalActorId ?? this.completedByLocalActorId,
      completedAt: completedAt ?? this.completedAt,
      note: note ?? this.note,
      linkedRecordId: linkedRecordId ?? this.linkedRecordId,
      overrideReason: overrideReason ?? this.overrideReason,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (petId.present) {
      map['pet_id'] = Variable<String>(petId.value);
    }
    if (completedByLocalActorId.present) {
      map['completed_by_local_actor_id'] = Variable<String>(
        completedByLocalActorId.value,
      );
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (linkedRecordId.present) {
      map['linked_record_id'] = Variable<String>(linkedRecordId.value);
    }
    if (overrideReason.present) {
      map['override_reason'] = Variable<String>(overrideReason.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CareCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('taskId: $taskId, ')
          ..write('petId: $petId, ')
          ..write('completedByLocalActorId: $completedByLocalActorId, ')
          ..write('completedAt: $completedAt, ')
          ..write('note: $note, ')
          ..write('linkedRecordId: $linkedRecordId, ')
          ..write('overrideReason: $overrideReason, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('createdAt: $createdAt, ')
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
  late final $MediaAssetsTable mediaAssets = $MediaAssetsTable(this);
  late final $PetsTable pets = $PetsTable(this);
  late final $UserPreferenceEntriesTable userPreferenceEntries =
      $UserPreferenceEntriesTable(this);
  late final $PetRecordsTable petRecords = $PetRecordsTable(this);
  late final $PetRecordMediaLinksTable petRecordMediaLinks =
      $PetRecordMediaLinksTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $CareTasksTable careTasks = $CareTasksTable(this);
  late final $CareCompletionsTable careCompletions = $CareCompletionsTable(
    this,
  );
  late final Index mediaAssetsLocalStorageKeyUniqueIdx = Index(
    'media_assets_local_storage_key_unique_idx',
    'CREATE UNIQUE INDEX media_assets_local_storage_key_unique_idx ON media_assets (local_storage_key)',
  );
  late final Index petsOwnerActiveIdx = Index(
    'pets_owner_active_idx',
    'CREATE INDEX pets_owner_active_idx ON pets (owner_id, deleted_at)',
  );
  late final Index petsOperationIdUniqueIdx = Index(
    'pets_operation_id_unique_idx',
    'CREATE UNIQUE INDEX pets_operation_id_unique_idx ON pets (operation_id)',
  );
  late final Index petRecordsPetTimelineIdx = Index(
    'pet_records_pet_timeline_idx',
    'CREATE INDEX pet_records_pet_timeline_idx ON pet_records (pet_id, deleted_at, occurred_at, id)',
  );
  late final Index petRecordsPetTypeHistoryIdx = Index(
    'pet_records_pet_type_history_idx',
    'CREATE INDEX pet_records_pet_type_history_idx ON pet_records (pet_id, record_type, deleted_at, occurred_at)',
  );
  late final Index petRecordMediaRecordOrderUniqueIdx = Index(
    'pet_record_media_record_order_unique_idx',
    'CREATE UNIQUE INDEX pet_record_media_record_order_unique_idx ON pet_record_media (record_id, sort_order)',
  );
  late final Index petRecordMediaMediaReferenceIdx = Index(
    'pet_record_media_media_reference_idx',
    'CREATE INDEX pet_record_media_media_reference_idx ON pet_record_media (media_asset_id)',
  );
  late final Index remindersPetScheduleIdx = Index(
    'reminders_pet_schedule_idx',
    'CREATE INDEX reminders_pet_schedule_idx ON reminders (pet_id, deleted_at, is_enabled, is_pinned, is_important, scheduled_at)',
  );
  late final Index careTasksPetStatusScheduleIdx = Index(
    'care_tasks_pet_status_schedule_idx',
    'CREATE INDEX care_tasks_pet_status_schedule_idx ON care_tasks (pet_id, status, scheduled_at)',
  );
  late final Index careTasksStatusDueIdx = Index(
    'care_tasks_status_due_idx',
    'CREATE INDEX care_tasks_status_due_idx ON care_tasks (status, due_at)',
  );
  late final Index careTasksPetHistoryIdx = Index(
    'care_tasks_pet_history_idx',
    'CREATE INDEX care_tasks_pet_history_idx ON care_tasks (pet_id, status, resolved_at)',
  );
  late final Index careTasksReminderOccurrenceUniqueIdx = Index(
    'care_tasks_reminder_occurrence_unique_idx',
    'CREATE UNIQUE INDEX care_tasks_reminder_occurrence_unique_idx ON care_tasks (source_reminder_id, scheduled_at)',
  );
  late final Index careCompletionsTaskUniqueIdx = Index(
    'care_completions_task_unique_idx',
    'CREATE UNIQUE INDEX care_completions_task_unique_idx ON care_completions (task_id)',
  );
  late final Index careCompletionsIdempotencyUniqueIdx = Index(
    'care_completions_idempotency_unique_idx',
    'CREATE UNIQUE INDEX care_completions_idempotency_unique_idx ON care_completions (idempotency_key)',
  );
  late final Index careCompletionsLinkedRecordUniqueIdx = Index(
    'care_completions_linked_record_unique_idx',
    'CREATE UNIQUE INDEX care_completions_linked_record_unique_idx ON care_completions (linked_record_id)',
  );
  late final Index careCompletionsPetHistoryIdx = Index(
    'care_completions_pet_history_idx',
    'CREATE INDEX care_completions_pet_history_idx ON care_completions (pet_id, completed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMetadataEntries,
    mediaAssets,
    pets,
    userPreferenceEntries,
    petRecords,
    petRecordMediaLinks,
    reminders,
    careTasks,
    careCompletions,
    mediaAssetsLocalStorageKeyUniqueIdx,
    petsOwnerActiveIdx,
    petsOperationIdUniqueIdx,
    petRecordsPetTimelineIdx,
    petRecordsPetTypeHistoryIdx,
    petRecordMediaRecordOrderUniqueIdx,
    petRecordMediaMediaReferenceIdx,
    remindersPetScheduleIdx,
    careTasksPetStatusScheduleIdx,
    careTasksStatusDueIdx,
    careTasksPetHistoryIdx,
    careTasksReminderOccurrenceUniqueIdx,
    careCompletionsTaskUniqueIdx,
    careCompletionsIdempotencyUniqueIdx,
    careCompletionsLinkedRecordUniqueIdx,
    careCompletionsPetHistoryIdx,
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
typedef $$MediaAssetsTableCreateCompanionBuilder =
    MediaAssetsCompanion Function({
      required String id,
      required String mediaType,
      required String localStorageKey,
      Value<String?> mimeType,
      Value<int?> width,
      Value<int?> height,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MediaAssetsTableUpdateCompanionBuilder =
    MediaAssetsCompanion Function({
      Value<String> id,
      Value<String> mediaType,
      Value<String> localStorageKey,
      Value<String?> mimeType,
      Value<int?> width,
      Value<int?> height,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MediaAssetsTableReferences
    extends BaseReferences<_$AppDatabase, $MediaAssetsTable, MediaAssetRow> {
  $$MediaAssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PetsTable, List<PetRow>> _petsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pets,
    aliasName: 'media_assets__id__pets__avatar_media_id',
  );

  $$PetsTableProcessedTableManager get petsRefs {
    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.avatarMediaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_petsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PetRecordMediaLinksTable, List<PetRecordMediaRow>>
  _petRecordMediaLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.petRecordMediaLinks,
        aliasName: 'media_assets__id__pet_record_media__media_asset_id',
      );

  $$PetRecordMediaLinksTableProcessedTableManager get petRecordMediaLinksRefs {
    final manager = $$PetRecordMediaLinksTableTableManager(
      $_db,
      $_db.petRecordMediaLinks,
    ).filter((f) => f.mediaAssetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _petRecordMediaLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableFilterComposer({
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

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localStorageKey => $composableBuilder(
    column: $table.localStorageKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> petsRefs(
    Expression<bool> Function($$PetsTableFilterComposer f) f,
  ) {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.avatarMediaId,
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
    return f(composer);
  }

  Expression<bool> petRecordMediaLinksRefs(
    Expression<bool> Function($$PetRecordMediaLinksTableFilterComposer f) f,
  ) {
    final $$PetRecordMediaLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petRecordMediaLinks,
      getReferencedColumn: (t) => t.mediaAssetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordMediaLinksTableFilterComposer(
            $db: $db,
            $table: $db.petRecordMediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localStorageKey => $composableBuilder(
    column: $table.localStorageKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaAssetsTable> {
  $$MediaAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get localStorageKey => $composableBuilder(
    column: $table.localStorageKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> petsRefs<T extends Object>(
    Expression<T> Function($$PetsTableAnnotationComposer a) f,
  ) {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pets,
      getReferencedColumn: (t) => t.avatarMediaId,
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
    return f(composer);
  }

  Expression<T> petRecordMediaLinksRefs<T extends Object>(
    Expression<T> Function($$PetRecordMediaLinksTableAnnotationComposer a) f,
  ) {
    final $$PetRecordMediaLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.petRecordMediaLinks,
          getReferencedColumn: (t) => t.mediaAssetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PetRecordMediaLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.petRecordMediaLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MediaAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaAssetsTable,
          MediaAssetRow,
          $$MediaAssetsTableFilterComposer,
          $$MediaAssetsTableOrderingComposer,
          $$MediaAssetsTableAnnotationComposer,
          $$MediaAssetsTableCreateCompanionBuilder,
          $$MediaAssetsTableUpdateCompanionBuilder,
          (MediaAssetRow, $$MediaAssetsTableReferences),
          MediaAssetRow,
          PrefetchHooks Function({bool petsRefs, bool petRecordMediaLinksRefs})
        > {
  $$MediaAssetsTableTableManager(_$AppDatabase db, $MediaAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String> localStorageKey = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion(
                id: id,
                mediaType: mediaType,
                localStorageKey: localStorageKey,
                mimeType: mimeType,
                width: width,
                height: height,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mediaType,
                required String localStorageKey,
                Value<String?> mimeType = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion.insert(
                id: id,
                mediaType: mediaType,
                localStorageKey: localStorageKey,
                mimeType: mimeType,
                width: width,
                height: height,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MediaAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({petsRefs = false, petRecordMediaLinksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (petsRefs) db.pets,
                    if (petRecordMediaLinksRefs) db.petRecordMediaLinks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (petsRefs)
                        await $_getPrefetchedData<
                          MediaAssetRow,
                          $MediaAssetsTable,
                          PetRow
                        >(
                          currentTable: table,
                          referencedTable: $$MediaAssetsTableReferences
                              ._petsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaAssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).petsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.avatarMediaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (petRecordMediaLinksRefs)
                        await $_getPrefetchedData<
                          MediaAssetRow,
                          $MediaAssetsTable,
                          PetRecordMediaRow
                        >(
                          currentTable: table,
                          referencedTable: $$MediaAssetsTableReferences
                              ._petRecordMediaLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaAssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).petRecordMediaLinksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.mediaAssetId == item.id,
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

typedef $$MediaAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaAssetsTable,
      MediaAssetRow,
      $$MediaAssetsTableFilterComposer,
      $$MediaAssetsTableOrderingComposer,
      $$MediaAssetsTableAnnotationComposer,
      $$MediaAssetsTableCreateCompanionBuilder,
      $$MediaAssetsTableUpdateCompanionBuilder,
      (MediaAssetRow, $$MediaAssetsTableReferences),
      MediaAssetRow,
      PrefetchHooks Function({bool petsRefs, bool petRecordMediaLinksRefs})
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
      Value<String?> avatarMediaId,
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
      Value<String?> avatarMediaId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String?> operationId,
      Value<int> rowid,
    });

final class $$PetsTableReferences
    extends BaseReferences<_$AppDatabase, $PetsTable, PetRow> {
  $$PetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MediaAssetsTable _avatarMediaIdTable(_$AppDatabase db) =>
      db.mediaAssets.createAlias('pets__avatar_media_id__media_assets__id');

  $$MediaAssetsTableProcessedTableManager? get avatarMediaId {
    final $_column = $_itemColumn<String>('avatar_media_id');
    if ($_column == null) return null;
    final manager = $$MediaAssetsTableTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_avatarMediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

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

  static MultiTypedResultKey<$PetRecordsTable, List<PetRecordRow>>
  _petRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.petRecords,
    aliasName: 'pets__id__pet_records__pet_id',
  );

  $$PetRecordsTableProcessedTableManager get petRecordsRefs {
    final manager = $$PetRecordsTableTableManager(
      $_db,
      $_db.petRecords,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_petRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'pets__id__reminders__pet_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CareTasksTable, List<CareTaskRow>>
  _careTasksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.careTasks,
    aliasName: 'pets__id__care_tasks__pet_id',
  );

  $$CareTasksTableProcessedTableManager get careTasksRefs {
    final manager = $$CareTasksTableTableManager(
      $_db,
      $_db.careTasks,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_careTasksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CareCompletionsTable, List<CareCompletionRow>>
  _careCompletionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.careCompletions,
    aliasName: 'pets__id__care_completions__pet_id',
  );

  $$CareCompletionsTableProcessedTableManager get careCompletionsRefs {
    final manager = $$CareCompletionsTableTableManager(
      $_db,
      $_db.careCompletions,
    ).filter((f) => f.petId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _careCompletionsRefsTable($_db),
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

  $$MediaAssetsTableFilterComposer get avatarMediaId {
    final $$MediaAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avatarMediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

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

  Expression<bool> petRecordsRefs(
    Expression<bool> Function($$PetRecordsTableFilterComposer f) f,
  ) {
    final $$PetRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petRecords,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordsTableFilterComposer(
            $db: $db,
            $table: $db.petRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> careTasksRefs(
    Expression<bool> Function($$CareTasksTableFilterComposer f) f,
  ) {
    final $$CareTasksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableFilterComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> careCompletionsRefs(
    Expression<bool> Function($$CareCompletionsTableFilterComposer f) f,
  ) {
    final $$CareCompletionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careCompletions,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareCompletionsTableFilterComposer(
            $db: $db,
            $table: $db.careCompletions,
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

  $$MediaAssetsTableOrderingComposer get avatarMediaId {
    final $$MediaAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avatarMediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  $$MediaAssetsTableAnnotationComposer get avatarMediaId {
    final $$MediaAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.avatarMediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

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

  Expression<T> petRecordsRefs<T extends Object>(
    Expression<T> Function($$PetRecordsTableAnnotationComposer a) f,
  ) {
    final $$PetRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petRecords,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.petRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> careTasksRefs<T extends Object>(
    Expression<T> Function($$CareTasksTableAnnotationComposer a) f,
  ) {
    final $$CareTasksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careTasks,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareTasksTableAnnotationComposer(
            $db: $db,
            $table: $db.careTasks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> careCompletionsRefs<T extends Object>(
    Expression<T> Function($$CareCompletionsTableAnnotationComposer a) f,
  ) {
    final $$CareCompletionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.careCompletions,
      getReferencedColumn: (t) => t.petId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CareCompletionsTableAnnotationComposer(
            $db: $db,
            $table: $db.careCompletions,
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
          PrefetchHooks Function({
            bool avatarMediaId,
            bool userPreferenceEntriesRefs,
            bool petRecordsRefs,
            bool remindersRefs,
            bool careTasksRefs,
            bool careCompletionsRefs,
          })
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
                Value<String?> avatarMediaId = const Value.absent(),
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
                avatarMediaId: avatarMediaId,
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
                Value<String?> avatarMediaId = const Value.absent(),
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
                avatarMediaId: avatarMediaId,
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
          prefetchHooksCallback:
              ({
                avatarMediaId = false,
                userPreferenceEntriesRefs = false,
                petRecordsRefs = false,
                remindersRefs = false,
                careTasksRefs = false,
                careCompletionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userPreferenceEntriesRefs) db.userPreferenceEntries,
                    if (petRecordsRefs) db.petRecords,
                    if (remindersRefs) db.reminders,
                    if (careTasksRefs) db.careTasks,
                    if (careCompletionsRefs) db.careCompletions,
                  ],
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
                        if (avatarMediaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.avatarMediaId,
                                    referencedTable: $$PetsTableReferences
                                        ._avatarMediaIdTable(db),
                                    referencedColumn: $$PetsTableReferences
                                        ._avatarMediaIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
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
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.currentPetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (petRecordsRefs)
                        await $_getPrefetchedData<
                          PetRow,
                          $PetsTable,
                          PetRecordRow
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._petRecordsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).petRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.petId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (remindersRefs)
                        await $_getPrefetchedData<
                          PetRow,
                          $PetsTable,
                          ReminderRow
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._remindersRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).remindersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.petId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (careTasksRefs)
                        await $_getPrefetchedData<
                          PetRow,
                          $PetsTable,
                          CareTaskRow
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._careTasksRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).careTasksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.petId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (careCompletionsRefs)
                        await $_getPrefetchedData<
                          PetRow,
                          $PetsTable,
                          CareCompletionRow
                        >(
                          currentTable: table,
                          referencedTable: $$PetsTableReferences
                              ._careCompletionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$PetsTableReferences(
                            db,
                            table,
                            p0,
                          ).careCompletionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.petId == item.id,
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
      PrefetchHooks Function({
        bool avatarMediaId,
        bool userPreferenceEntriesRefs,
        bool petRecordsRefs,
        bool remindersRefs,
        bool careTasksRefs,
        bool careCompletionsRefs,
      })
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
typedef $$PetRecordsTableCreateCompanionBuilder =
    PetRecordsCompanion Function({
      required String id,
      required String petId,
      required String recordType,
      required String title,
      Value<String?> content,
      Value<String?> customTypeName,
      Value<String?> valueLabel,
      Value<double?> weightValue,
      Value<String?> weightUnit,
      required DateTime occurredAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PetRecordsTableUpdateCompanionBuilder =
    PetRecordsCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> recordType,
      Value<String> title,
      Value<String?> content,
      Value<String?> customTypeName,
      Value<String?> valueLabel,
      Value<double?> weightValue,
      Value<String?> weightUnit,
      Value<DateTime> occurredAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$PetRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $PetRecordsTable, PetRecordRow> {
  $$PetRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('pet_records__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PetRecordMediaLinksTable, List<PetRecordMediaRow>>
  _petRecordMediaLinksRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.petRecordMediaLinks,
        aliasName: 'pet_records__id__pet_record_media__record_id',
      );

  $$PetRecordMediaLinksTableProcessedTableManager get petRecordMediaLinksRefs {
    final manager = $$PetRecordMediaLinksTableTableManager(
      $_db,
      $_db.petRecordMediaLinks,
    ).filter((f) => f.recordId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _petRecordMediaLinksRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PetRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PetRecordsTable> {
  $$PetRecordsTableFilterComposer({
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

  ColumnFilters<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customTypeName => $composableBuilder(
    column: $table.customTypeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueLabel => $composableBuilder(
    column: $table.valueLabel,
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

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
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

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

  Expression<bool> petRecordMediaLinksRefs(
    Expression<bool> Function($$PetRecordMediaLinksTableFilterComposer f) f,
  ) {
    final $$PetRecordMediaLinksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.petRecordMediaLinks,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordMediaLinksTableFilterComposer(
            $db: $db,
            $table: $db.petRecordMediaLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PetRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PetRecordsTable> {
  $$PetRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customTypeName => $composableBuilder(
    column: $table.customTypeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueLabel => $composableBuilder(
    column: $table.valueLabel,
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

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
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

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$PetRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetRecordsTable> {
  $$PetRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get recordType => $composableBuilder(
    column: $table.recordType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get customTypeName => $composableBuilder(
    column: $table.customTypeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valueLabel => $composableBuilder(
    column: $table.valueLabel,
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

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

  Expression<T> petRecordMediaLinksRefs<T extends Object>(
    Expression<T> Function($$PetRecordMediaLinksTableAnnotationComposer a) f,
  ) {
    final $$PetRecordMediaLinksTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.petRecordMediaLinks,
          getReferencedColumn: (t) => t.recordId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PetRecordMediaLinksTableAnnotationComposer(
                $db: $db,
                $table: $db.petRecordMediaLinks,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PetRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetRecordsTable,
          PetRecordRow,
          $$PetRecordsTableFilterComposer,
          $$PetRecordsTableOrderingComposer,
          $$PetRecordsTableAnnotationComposer,
          $$PetRecordsTableCreateCompanionBuilder,
          $$PetRecordsTableUpdateCompanionBuilder,
          (PetRecordRow, $$PetRecordsTableReferences),
          PetRecordRow,
          PrefetchHooks Function({bool petId, bool petRecordMediaLinksRefs})
        > {
  $$PetRecordsTableTableManager(_$AppDatabase db, $PetRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PetRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> recordType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> content = const Value.absent(),
                Value<String?> customTypeName = const Value.absent(),
                Value<String?> valueLabel = const Value.absent(),
                Value<double?> weightValue = const Value.absent(),
                Value<String?> weightUnit = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetRecordsCompanion(
                id: id,
                petId: petId,
                recordType: recordType,
                title: title,
                content: content,
                customTypeName: customTypeName,
                valueLabel: valueLabel,
                weightValue: weightValue,
                weightUnit: weightUnit,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String recordType,
                required String title,
                Value<String?> content = const Value.absent(),
                Value<String?> customTypeName = const Value.absent(),
                Value<String?> valueLabel = const Value.absent(),
                Value<double?> weightValue = const Value.absent(),
                Value<String?> weightUnit = const Value.absent(),
                required DateTime occurredAt,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetRecordsCompanion.insert(
                id: id,
                petId: petId,
                recordType: recordType,
                title: title,
                content: content,
                customTypeName: customTypeName,
                valueLabel: valueLabel,
                weightValue: weightValue,
                weightUnit: weightUnit,
                occurredAt: occurredAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PetRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({petId = false, petRecordMediaLinksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (petRecordMediaLinksRefs) db.petRecordMediaLinks,
                  ],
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
                        if (petId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.petId,
                                    referencedTable: $$PetRecordsTableReferences
                                        ._petIdTable(db),
                                    referencedColumn:
                                        $$PetRecordsTableReferences
                                            ._petIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (petRecordMediaLinksRefs)
                        await $_getPrefetchedData<
                          PetRecordRow,
                          $PetRecordsTable,
                          PetRecordMediaRow
                        >(
                          currentTable: table,
                          referencedTable: $$PetRecordsTableReferences
                              ._petRecordMediaLinksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PetRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).petRecordMediaLinksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.recordId == item.id,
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

typedef $$PetRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetRecordsTable,
      PetRecordRow,
      $$PetRecordsTableFilterComposer,
      $$PetRecordsTableOrderingComposer,
      $$PetRecordsTableAnnotationComposer,
      $$PetRecordsTableCreateCompanionBuilder,
      $$PetRecordsTableUpdateCompanionBuilder,
      (PetRecordRow, $$PetRecordsTableReferences),
      PetRecordRow,
      PrefetchHooks Function({bool petId, bool petRecordMediaLinksRefs})
    >;
typedef $$PetRecordMediaLinksTableCreateCompanionBuilder =
    PetRecordMediaLinksCompanion Function({
      required String recordId,
      required String mediaAssetId,
      required int sortOrder,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PetRecordMediaLinksTableUpdateCompanionBuilder =
    PetRecordMediaLinksCompanion Function({
      Value<String> recordId,
      Value<String> mediaAssetId,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$PetRecordMediaLinksTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PetRecordMediaLinksTable,
          PetRecordMediaRow
        > {
  $$PetRecordMediaLinksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetRecordsTable _recordIdTable(_$AppDatabase db) =>
      db.petRecords.createAlias('pet_record_media__record_id__pet_records__id');

  $$PetRecordsTableProcessedTableManager get recordId {
    final $_column = $_itemColumn<String>('record_id')!;

    final manager = $$PetRecordsTableTableManager(
      $_db,
      $_db.petRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MediaAssetsTable _mediaAssetIdTable(_$AppDatabase db) => db
      .mediaAssets
      .createAlias('pet_record_media__media_asset_id__media_assets__id');

  $$MediaAssetsTableProcessedTableManager get mediaAssetId {
    final $_column = $_itemColumn<String>('media_asset_id')!;

    final manager = $$MediaAssetsTableTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaAssetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PetRecordMediaLinksTableFilterComposer
    extends Composer<_$AppDatabase, $PetRecordMediaLinksTable> {
  $$PetRecordMediaLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetRecordsTableFilterComposer get recordId {
    final $$PetRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.petRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordsTableFilterComposer(
            $db: $db,
            $table: $db.petRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableFilterComposer get mediaAssetId {
    final $$MediaAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaAssetId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetRecordMediaLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $PetRecordMediaLinksTable> {
  $$PetRecordMediaLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetRecordsTableOrderingComposer get recordId {
    final $$PetRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.petRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.petRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableOrderingComposer get mediaAssetId {
    final $$MediaAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaAssetId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetRecordMediaLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PetRecordMediaLinksTable> {
  $$PetRecordMediaLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PetRecordsTableAnnotationComposer get recordId {
    final $$PetRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.petRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PetRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.petRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MediaAssetsTableAnnotationComposer get mediaAssetId {
    final $$MediaAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaAssetId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PetRecordMediaLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PetRecordMediaLinksTable,
          PetRecordMediaRow,
          $$PetRecordMediaLinksTableFilterComposer,
          $$PetRecordMediaLinksTableOrderingComposer,
          $$PetRecordMediaLinksTableAnnotationComposer,
          $$PetRecordMediaLinksTableCreateCompanionBuilder,
          $$PetRecordMediaLinksTableUpdateCompanionBuilder,
          (PetRecordMediaRow, $$PetRecordMediaLinksTableReferences),
          PetRecordMediaRow,
          PrefetchHooks Function({bool recordId, bool mediaAssetId})
        > {
  $$PetRecordMediaLinksTableTableManager(
    _$AppDatabase db,
    $PetRecordMediaLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PetRecordMediaLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PetRecordMediaLinksTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PetRecordMediaLinksTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> recordId = const Value.absent(),
                Value<String> mediaAssetId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PetRecordMediaLinksCompanion(
                recordId: recordId,
                mediaAssetId: mediaAssetId,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String recordId,
                required String mediaAssetId,
                required int sortOrder,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PetRecordMediaLinksCompanion.insert(
                recordId: recordId,
                mediaAssetId: mediaAssetId,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PetRecordMediaLinksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordId = false, mediaAssetId = false}) {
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
                    if (recordId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordId,
                                referencedTable:
                                    $$PetRecordMediaLinksTableReferences
                                        ._recordIdTable(db),
                                referencedColumn:
                                    $$PetRecordMediaLinksTableReferences
                                        ._recordIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (mediaAssetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.mediaAssetId,
                                referencedTable:
                                    $$PetRecordMediaLinksTableReferences
                                        ._mediaAssetIdTable(db),
                                referencedColumn:
                                    $$PetRecordMediaLinksTableReferences
                                        ._mediaAssetIdTable(db)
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

typedef $$PetRecordMediaLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PetRecordMediaLinksTable,
      PetRecordMediaRow,
      $$PetRecordMediaLinksTableFilterComposer,
      $$PetRecordMediaLinksTableOrderingComposer,
      $$PetRecordMediaLinksTableAnnotationComposer,
      $$PetRecordMediaLinksTableCreateCompanionBuilder,
      $$PetRecordMediaLinksTableUpdateCompanionBuilder,
      (PetRecordMediaRow, $$PetRecordMediaLinksTableReferences),
      PetRecordMediaRow,
      PrefetchHooks Function({bool recordId, bool mediaAssetId})
    >;
typedef $$RemindersTableCreateCompanionBuilder =
    RemindersCompanion Function({
      required String id,
      required String petId,
      required String reminderType,
      required String title,
      required DateTime scheduledAt,
      Value<String> repeatKind,
      Value<int?> repeatIntervalDays,
      Value<int?> repeatWeekdaysMask,
      Value<int?> repeatMonthDay,
      Value<bool> isEnabled,
      Value<bool> isPinned,
      Value<bool> isImportant,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$RemindersTableUpdateCompanionBuilder =
    RemindersCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> reminderType,
      Value<String> title,
      Value<DateTime> scheduledAt,
      Value<String> repeatKind,
      Value<int?> repeatIntervalDays,
      Value<int?> repeatWeekdaysMask,
      Value<int?> repeatMonthDay,
      Value<bool> isEnabled,
      Value<bool> isPinned,
      Value<bool> isImportant,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$RemindersTableReferences
    extends BaseReferences<_$AppDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('reminders__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnFilters<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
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

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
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

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reminderType => $composableBuilder(
    column: $table.reminderType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isImportant => $composableBuilder(
    column: $table.isImportant,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool petId})
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> reminderType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<String> repeatKind = const Value.absent(),
                Value<int?> repeatIntervalDays = const Value.absent(),
                Value<int?> repeatWeekdaysMask = const Value.absent(),
                Value<int?> repeatMonthDay = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isImportant = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                petId: petId,
                reminderType: reminderType,
                title: title,
                scheduledAt: scheduledAt,
                repeatKind: repeatKind,
                repeatIntervalDays: repeatIntervalDays,
                repeatWeekdaysMask: repeatWeekdaysMask,
                repeatMonthDay: repeatMonthDay,
                isEnabled: isEnabled,
                isPinned: isPinned,
                isImportant: isImportant,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String reminderType,
                required String title,
                required DateTime scheduledAt,
                Value<String> repeatKind = const Value.absent(),
                Value<int?> repeatIntervalDays = const Value.absent(),
                Value<int?> repeatWeekdaysMask = const Value.absent(),
                Value<int?> repeatMonthDay = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isImportant = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                petId: petId,
                reminderType: reminderType,
                title: title,
                scheduledAt: scheduledAt,
                repeatKind: repeatKind,
                repeatIntervalDays: repeatIntervalDays,
                repeatWeekdaysMask: repeatWeekdaysMask,
                repeatMonthDay: repeatMonthDay,
                isEnabled: isEnabled,
                isPinned: isPinned,
                isImportant: isImportant,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.petId,
                                referencedTable: $$RemindersTableReferences
                                    ._petIdTable(db),
                                referencedColumn: $$RemindersTableReferences
                                    ._petIdTable(db)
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool petId})
    >;
typedef $$CareTasksTableCreateCompanionBuilder =
    CareTasksCompanion Function({
      required String id,
      required String petId,
      required String taskType,
      required String title,
      required DateTime scheduledAt,
      Value<DateTime?> dueAt,
      Value<String> repeatKind,
      Value<int?> repeatIntervalDays,
      Value<int?> repeatWeekdaysMask,
      Value<int?> repeatMonthDay,
      Value<String> status,
      Value<String> priority,
      Value<String?> sourceReminderId,
      Value<String?> generatedRecordType,
      Value<String?> skipReason,
      Value<String?> resolvedByLocalActorId,
      Value<DateTime?> resolvedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CareTasksTableUpdateCompanionBuilder =
    CareTasksCompanion Function({
      Value<String> id,
      Value<String> petId,
      Value<String> taskType,
      Value<String> title,
      Value<DateTime> scheduledAt,
      Value<DateTime?> dueAt,
      Value<String> repeatKind,
      Value<int?> repeatIntervalDays,
      Value<int?> repeatWeekdaysMask,
      Value<int?> repeatMonthDay,
      Value<String> status,
      Value<String> priority,
      Value<String?> sourceReminderId,
      Value<String?> generatedRecordType,
      Value<String?> skipReason,
      Value<String?> resolvedByLocalActorId,
      Value<DateTime?> resolvedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CareTasksTableReferences
    extends BaseReferences<_$AppDatabase, $CareTasksTable, CareTaskRow> {
  $$CareTasksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('care_tasks__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CareTasksTableFilterComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableFilterComposer({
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

  ColumnFilters<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceReminderId => $composableBuilder(
    column: $table.sourceReminderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get generatedRecordType => $composableBuilder(
    column: $table.generatedRecordType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skipReason => $composableBuilder(
    column: $table.skipReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolvedByLocalActorId => $composableBuilder(
    column: $table.resolvedByLocalActorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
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

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareTasksTableOrderingComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableOrderingComposer({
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

  ColumnOrderings<String> get taskType => $composableBuilder(
    column: $table.taskType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceReminderId => $composableBuilder(
    column: $table.sourceReminderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get generatedRecordType => $composableBuilder(
    column: $table.generatedRecordType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skipReason => $composableBuilder(
    column: $table.skipReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedByLocalActorId => $composableBuilder(
    column: $table.resolvedByLocalActorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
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

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareTasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareTasksTable> {
  $$CareTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskType =>
      $composableBuilder(column: $table.taskType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt => $composableBuilder(
    column: $table.scheduledAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<String> get repeatKind => $composableBuilder(
    column: $table.repeatKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatIntervalDays => $composableBuilder(
    column: $table.repeatIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatWeekdaysMask => $composableBuilder(
    column: $table.repeatWeekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatMonthDay => $composableBuilder(
    column: $table.repeatMonthDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get sourceReminderId => $composableBuilder(
    column: $table.sourceReminderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get generatedRecordType => $composableBuilder(
    column: $table.generatedRecordType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skipReason => $composableBuilder(
    column: $table.skipReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resolvedByLocalActorId => $composableBuilder(
    column: $table.resolvedByLocalActorId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get resolvedAt => $composableBuilder(
    column: $table.resolvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareTasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareTasksTable,
          CareTaskRow,
          $$CareTasksTableFilterComposer,
          $$CareTasksTableOrderingComposer,
          $$CareTasksTableAnnotationComposer,
          $$CareTasksTableCreateCompanionBuilder,
          $$CareTasksTableUpdateCompanionBuilder,
          (CareTaskRow, $$CareTasksTableReferences),
          CareTaskRow,
          PrefetchHooks Function({bool petId})
        > {
  $$CareTasksTableTableManager(_$AppDatabase db, $CareTasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> taskType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<String> repeatKind = const Value.absent(),
                Value<int?> repeatIntervalDays = const Value.absent(),
                Value<int?> repeatWeekdaysMask = const Value.absent(),
                Value<int?> repeatMonthDay = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> sourceReminderId = const Value.absent(),
                Value<String?> generatedRecordType = const Value.absent(),
                Value<String?> skipReason = const Value.absent(),
                Value<String?> resolvedByLocalActorId = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareTasksCompanion(
                id: id,
                petId: petId,
                taskType: taskType,
                title: title,
                scheduledAt: scheduledAt,
                dueAt: dueAt,
                repeatKind: repeatKind,
                repeatIntervalDays: repeatIntervalDays,
                repeatWeekdaysMask: repeatWeekdaysMask,
                repeatMonthDay: repeatMonthDay,
                status: status,
                priority: priority,
                sourceReminderId: sourceReminderId,
                generatedRecordType: generatedRecordType,
                skipReason: skipReason,
                resolvedByLocalActorId: resolvedByLocalActorId,
                resolvedAt: resolvedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String petId,
                required String taskType,
                required String title,
                required DateTime scheduledAt,
                Value<DateTime?> dueAt = const Value.absent(),
                Value<String> repeatKind = const Value.absent(),
                Value<int?> repeatIntervalDays = const Value.absent(),
                Value<int?> repeatWeekdaysMask = const Value.absent(),
                Value<int?> repeatMonthDay = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> priority = const Value.absent(),
                Value<String?> sourceReminderId = const Value.absent(),
                Value<String?> generatedRecordType = const Value.absent(),
                Value<String?> skipReason = const Value.absent(),
                Value<String?> resolvedByLocalActorId = const Value.absent(),
                Value<DateTime?> resolvedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CareTasksCompanion.insert(
                id: id,
                petId: petId,
                taskType: taskType,
                title: title,
                scheduledAt: scheduledAt,
                dueAt: dueAt,
                repeatKind: repeatKind,
                repeatIntervalDays: repeatIntervalDays,
                repeatWeekdaysMask: repeatWeekdaysMask,
                repeatMonthDay: repeatMonthDay,
                status: status,
                priority: priority,
                sourceReminderId: sourceReminderId,
                generatedRecordType: generatedRecordType,
                skipReason: skipReason,
                resolvedByLocalActorId: resolvedByLocalActorId,
                resolvedAt: resolvedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CareTasksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.petId,
                                referencedTable: $$CareTasksTableReferences
                                    ._petIdTable(db),
                                referencedColumn: $$CareTasksTableReferences
                                    ._petIdTable(db)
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

typedef $$CareTasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareTasksTable,
      CareTaskRow,
      $$CareTasksTableFilterComposer,
      $$CareTasksTableOrderingComposer,
      $$CareTasksTableAnnotationComposer,
      $$CareTasksTableCreateCompanionBuilder,
      $$CareTasksTableUpdateCompanionBuilder,
      (CareTaskRow, $$CareTasksTableReferences),
      CareTaskRow,
      PrefetchHooks Function({bool petId})
    >;
typedef $$CareCompletionsTableCreateCompanionBuilder =
    CareCompletionsCompanion Function({
      required String id,
      required String taskId,
      required String petId,
      required String completedByLocalActorId,
      required DateTime completedAt,
      Value<String?> note,
      Value<String?> linkedRecordId,
      Value<String?> overrideReason,
      required String idempotencyKey,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CareCompletionsTableUpdateCompanionBuilder =
    CareCompletionsCompanion Function({
      Value<String> id,
      Value<String> taskId,
      Value<String> petId,
      Value<String> completedByLocalActorId,
      Value<DateTime> completedAt,
      Value<String?> note,
      Value<String?> linkedRecordId,
      Value<String?> overrideReason,
      Value<String> idempotencyKey,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$CareCompletionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CareCompletionsTable,
          CareCompletionRow
        > {
  $$CareCompletionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PetsTable _petIdTable(_$AppDatabase db) =>
      db.pets.createAlias('care_completions__pet_id__pets__id');

  $$PetsTableProcessedTableManager get petId {
    final $_column = $_itemColumn<String>('pet_id')!;

    final manager = $$PetsTableTableManager(
      $_db,
      $_db.pets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_petIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CareCompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableFilterComposer({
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

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedByLocalActorId => $composableBuilder(
    column: $table.completedByLocalActorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedRecordId => $composableBuilder(
    column: $table.linkedRecordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PetsTableFilterComposer get petId {
    final $$PetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareCompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableOrderingComposer({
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

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedByLocalActorId => $composableBuilder(
    column: $table.completedByLocalActorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedRecordId => $composableBuilder(
    column: $table.linkedRecordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PetsTableOrderingComposer get petId {
    final $$PetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareCompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CareCompletionsTable> {
  $$CareCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get completedByLocalActorId => $composableBuilder(
    column: $table.completedByLocalActorId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get linkedRecordId => $composableBuilder(
    column: $table.linkedRecordId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overrideReason => $composableBuilder(
    column: $table.overrideReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PetsTableAnnotationComposer get petId {
    final $$PetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.petId,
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

class $$CareCompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CareCompletionsTable,
          CareCompletionRow,
          $$CareCompletionsTableFilterComposer,
          $$CareCompletionsTableOrderingComposer,
          $$CareCompletionsTableAnnotationComposer,
          $$CareCompletionsTableCreateCompanionBuilder,
          $$CareCompletionsTableUpdateCompanionBuilder,
          (CareCompletionRow, $$CareCompletionsTableReferences),
          CareCompletionRow,
          PrefetchHooks Function({bool petId})
        > {
  $$CareCompletionsTableTableManager(
    _$AppDatabase db,
    $CareCompletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CareCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CareCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CareCompletionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> petId = const Value.absent(),
                Value<String> completedByLocalActorId = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> linkedRecordId = const Value.absent(),
                Value<String?> overrideReason = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CareCompletionsCompanion(
                id: id,
                taskId: taskId,
                petId: petId,
                completedByLocalActorId: completedByLocalActorId,
                completedAt: completedAt,
                note: note,
                linkedRecordId: linkedRecordId,
                overrideReason: overrideReason,
                idempotencyKey: idempotencyKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String taskId,
                required String petId,
                required String completedByLocalActorId,
                required DateTime completedAt,
                Value<String?> note = const Value.absent(),
                Value<String?> linkedRecordId = const Value.absent(),
                Value<String?> overrideReason = const Value.absent(),
                required String idempotencyKey,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CareCompletionsCompanion.insert(
                id: id,
                taskId: taskId,
                petId: petId,
                completedByLocalActorId: completedByLocalActorId,
                completedAt: completedAt,
                note: note,
                linkedRecordId: linkedRecordId,
                overrideReason: overrideReason,
                idempotencyKey: idempotencyKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CareCompletionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({petId = false}) {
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
                    if (petId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.petId,
                                referencedTable:
                                    $$CareCompletionsTableReferences
                                        ._petIdTable(db),
                                referencedColumn:
                                    $$CareCompletionsTableReferences
                                        ._petIdTable(db)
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

typedef $$CareCompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CareCompletionsTable,
      CareCompletionRow,
      $$CareCompletionsTableFilterComposer,
      $$CareCompletionsTableOrderingComposer,
      $$CareCompletionsTableAnnotationComposer,
      $$CareCompletionsTableCreateCompanionBuilder,
      $$CareCompletionsTableUpdateCompanionBuilder,
      (CareCompletionRow, $$CareCompletionsTableReferences),
      CareCompletionRow,
      PrefetchHooks Function({bool petId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetadataEntriesTableTableManager get appMetadataEntries =>
      $$AppMetadataEntriesTableTableManager(_db, _db.appMetadataEntries);
  $$MediaAssetsTableTableManager get mediaAssets =>
      $$MediaAssetsTableTableManager(_db, _db.mediaAssets);
  $$PetsTableTableManager get pets => $$PetsTableTableManager(_db, _db.pets);
  $$UserPreferenceEntriesTableTableManager get userPreferenceEntries =>
      $$UserPreferenceEntriesTableTableManager(_db, _db.userPreferenceEntries);
  $$PetRecordsTableTableManager get petRecords =>
      $$PetRecordsTableTableManager(_db, _db.petRecords);
  $$PetRecordMediaLinksTableTableManager get petRecordMediaLinks =>
      $$PetRecordMediaLinksTableTableManager(_db, _db.petRecordMediaLinks);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$CareTasksTableTableManager get careTasks =>
      $$CareTasksTableTableManager(_db, _db.careTasks);
  $$CareCompletionsTableTableManager get careCompletions =>
      $$CareCompletionsTableTableManager(_db, _db.careCompletions);
}
