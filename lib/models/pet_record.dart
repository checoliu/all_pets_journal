import 'weight_unit.dart';

enum PetRecordType {
  dailyNote,
  feeding,
  drinking,
  elimination,
  weight,
  health,
  vaccine,
  deworming,
  medication,
  walk,
  cageCleaning,
  molt,
  waterTemperature,
  waterChange,
  waterQuality,
  aquariumCleaning,
  temperature,
  humidity,
  shed,
  lightingCheck,
  activity,
  custom,
}

extension PetRecordTypeX on PetRecordType {
  String get label => switch (this) {
    PetRecordType.dailyNote => '日常',
    PetRecordType.feeding => '喂食',
    PetRecordType.drinking => '饮水',
    PetRecordType.elimination => '排便',
    PetRecordType.weight => '体重',
    PetRecordType.health => '健康',
    PetRecordType.vaccine => '疫苗',
    PetRecordType.deworming => '驱虫',
    PetRecordType.medication => '用药',
    PetRecordType.walk => '散步',
    PetRecordType.cageCleaning => '笼舍清洁',
    PetRecordType.molt => '换羽',
    PetRecordType.waterTemperature => '水温',
    PetRecordType.waterChange => '换水',
    PetRecordType.waterQuality => '水质',
    PetRecordType.aquariumCleaning => '鱼缸清洁',
    PetRecordType.temperature => '温度',
    PetRecordType.humidity => '湿度',
    PetRecordType.shed => '蜕皮',
    PetRecordType.lightingCheck => '灯具检查',
    PetRecordType.activity => '活动情况',
    PetRecordType.custom => '自定义',
  };

  String get persistenceCode => switch (this) {
    PetRecordType.dailyNote => 'daily_note',
    PetRecordType.feeding => 'feeding',
    PetRecordType.drinking => 'drinking',
    PetRecordType.elimination => 'elimination',
    PetRecordType.weight => 'weight',
    PetRecordType.health => 'health',
    PetRecordType.vaccine => 'vaccine',
    PetRecordType.deworming => 'deworming',
    PetRecordType.medication => 'medication',
    PetRecordType.walk => 'walk',
    PetRecordType.cageCleaning => 'cage_cleaning',
    PetRecordType.molt => 'molt',
    PetRecordType.waterTemperature => 'water_temperature',
    PetRecordType.waterChange => 'water_change',
    PetRecordType.waterQuality => 'water_quality',
    PetRecordType.aquariumCleaning => 'aquarium_cleaning',
    PetRecordType.temperature => 'temperature',
    PetRecordType.humidity => 'humidity',
    PetRecordType.shed => 'shed',
    PetRecordType.lightingCheck => 'lighting_check',
    PetRecordType.activity => 'activity',
    PetRecordType.custom => 'custom',
  };

  static PetRecordType fromPersistenceCode(String code) {
    for (final value in PetRecordType.values) {
      if (value.persistenceCode == code) {
        return value;
      }
    }
    throw FormatException('未知的记录类型代码：$code');
  }
}

class PetRecord {
  PetRecord({
    required this.id,
    required this.petId,
    required this.type,
    required this.title,
    required this.occurredAt,
    this.content = '',
    this.customTypeName,
    this.valueLabel,
    this.weightValue,
    this.weightUnit,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : createdAt = (createdAt ?? occurredAt).toLocal(),
       updatedAt = (updatedAt ?? createdAt ?? occurredAt).toLocal();

  final String id;
  final String petId;
  final PetRecordType type;
  final String title;
  final String content;
  final String? customTypeName;
  final String? valueLabel;
  final double? weightValue;
  final WeightUnit? weightUnit;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  String get displayTypeLabel {
    final customName = customTypeName?.trim();
    if (type == PetRecordType.custom &&
        customName != null &&
        customName.isNotEmpty) {
      return customName;
    }
    return type.label;
  }

  PetRecord copyWith({
    PetRecordType? type,
    String? title,
    String? content,
    String? customTypeName,
    String? valueLabel,
    double? weightValue,
    WeightUnit? weightUnit,
    DateTime? occurredAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return PetRecord(
      id: id,
      petId: petId,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      customTypeName: customTypeName ?? this.customTypeName,
      valueLabel: valueLabel ?? this.valueLabel,
      weightValue: weightValue ?? this.weightValue,
      weightUnit: weightUnit ?? this.weightUnit,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}
