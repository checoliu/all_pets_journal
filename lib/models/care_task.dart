import 'pet_record.dart';

enum CareTaskType {
  feeding,
  drinking,
  eliminationObservation,
  deworming,
  medication,
  walk,
  weight,
  cageCleaning,
  healthObservation,
  waterTemperature,
  waterQuality,
  waterChange,
  temperature,
  humidity,
  lightingCheck,
  activityObservation,
  custom,
}

extension CareTaskTypeX on CareTaskType {
  String get label => switch (this) {
    CareTaskType.feeding => '喂食',
    CareTaskType.drinking => '饮水',
    CareTaskType.eliminationObservation => '排泄观察',
    CareTaskType.deworming => '驱虫',
    CareTaskType.medication => '用药',
    CareTaskType.walk => '散步',
    CareTaskType.weight => '体重',
    CareTaskType.cageCleaning => '环境清洁',
    CareTaskType.healthObservation => '状态观察',
    CareTaskType.waterTemperature => '水温',
    CareTaskType.waterQuality => '水质',
    CareTaskType.waterChange => '换水',
    CareTaskType.temperature => '温度',
    CareTaskType.humidity => '湿度',
    CareTaskType.lightingCheck => '灯具检查',
    CareTaskType.activityObservation => '活动观察',
    CareTaskType.custom => '自定义',
  };
}

enum CareTaskStatus { pending, completed, skipped, overdue, cancelled }

extension CareTaskStatusX on CareTaskStatus {
  String get label => switch (this) {
    CareTaskStatus.pending => '待完成',
    CareTaskStatus.completed => '已完成',
    CareTaskStatus.skipped => '已跳过',
    CareTaskStatus.overdue => '已逾期',
    CareTaskStatus.cancelled => '已取消',
  };
}

enum CareTaskPriority { low, normal, high }

extension CareTaskPriorityX on CareTaskPriority {
  String get label => switch (this) {
    CareTaskPriority.low => '低优先级',
    CareTaskPriority.normal => '普通',
    CareTaskPriority.high => '优先处理',
  };
}

enum CareRepeatFrequency { once, daily, everyNDays, weekly }

class CareRepeatRule {
  const CareRepeatRule._({
    required this.frequency,
    this.intervalDays,
    this.weekdays = const {},
  });

  const CareRepeatRule.once() : this._(frequency: CareRepeatFrequency.once);

  const CareRepeatRule.daily() : this._(frequency: CareRepeatFrequency.daily);

  const CareRepeatRule.everyNDays(int days)
    : this._(frequency: CareRepeatFrequency.everyNDays, intervalDays: days);

  const CareRepeatRule.weekly(Set<int> weekdays)
    : this._(frequency: CareRepeatFrequency.weekly, weekdays: weekdays);

  final CareRepeatFrequency frequency;
  final int? intervalDays;

  /// 使用 Dart 的本地星期定义：周一为 1，周日为 7。
  final Set<int> weekdays;

  String get label => switch (frequency) {
    CareRepeatFrequency.once => '单次',
    CareRepeatFrequency.daily => '每天',
    CareRepeatFrequency.everyNDays => '每 ${intervalDays ?? 1} 天',
    CareRepeatFrequency.weekly => '每周',
  };
}

class CareTask {
  const CareTask({
    required this.id,
    required this.petId,
    required this.title,
    required this.taskType,
    required this.scheduledAt,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.dueAt,
    this.repeatRule,
    this.sourceReminderId,
    this.generatedRecordType,
    this.skipReason,
    this.resolvedBy,
    this.resolvedAt,
  });

  final String id;
  final String petId;
  final String title;
  final CareTaskType taskType;
  final DateTime scheduledAt;
  final DateTime? dueAt;
  final CareRepeatRule? repeatRule;
  final CareTaskStatus status;
  final CareTaskPriority priority;
  final String? sourceReminderId;
  final PetRecordType? generatedRecordType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? skipReason;
  final String? resolvedBy;
  final DateTime? resolvedAt;

  CareTask copyWith({
    String? id,
    String? petId,
    String? title,
    CareTaskType? taskType,
    DateTime? scheduledAt,
    DateTime? dueAt,
    CareRepeatRule? repeatRule,
    CareTaskStatus? status,
    CareTaskPriority? priority,
    String? sourceReminderId,
    PetRecordType? generatedRecordType,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? skipReason,
    String? resolvedBy,
    DateTime? resolvedAt,
  }) {
    return CareTask(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      title: title ?? this.title,
      taskType: taskType ?? this.taskType,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      dueAt: dueAt ?? this.dueAt,
      repeatRule: repeatRule ?? this.repeatRule,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      sourceReminderId: sourceReminderId ?? this.sourceReminderId,
      generatedRecordType: generatedRecordType ?? this.generatedRecordType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      skipReason: skipReason ?? this.skipReason,
      resolvedBy: resolvedBy ?? this.resolvedBy,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }
}
