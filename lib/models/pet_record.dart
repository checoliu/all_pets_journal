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
  photo,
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
    PetRecordType.photo => '照片',
    PetRecordType.custom => '自定义',
  };
}

class PetRecord {
  const PetRecord({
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
    this.photoIds = const [],
  });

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
  final List<String> photoIds;

  String get displayTypeLabel {
    final customName = customTypeName?.trim();
    if (type == PetRecordType.custom &&
        customName != null &&
        customName.isNotEmpty) {
      return customName;
    }
    return type.label;
  }
}
