import 'care_task.dart';

enum ReminderType {
  vaccine,
  deworming,
  checkup,
  bathing,
  medication,
  nailTrim,
  waterChange,
  enclosureCleaning,
  feeding,
  drinking,
  walk,
  waterQuality,
  lightingCheck,
  custom,
}

extension ReminderTypeX on ReminderType {
  String get persistenceCode => switch (this) {
    ReminderType.vaccine => 'vaccine',
    ReminderType.deworming => 'deworming',
    ReminderType.checkup => 'checkup',
    ReminderType.bathing => 'bathing',
    ReminderType.medication => 'medication',
    ReminderType.nailTrim => 'nail_trim',
    ReminderType.waterChange => 'water_change',
    ReminderType.enclosureCleaning => 'enclosure_cleaning',
    ReminderType.feeding => 'feeding',
    ReminderType.drinking => 'drinking',
    ReminderType.walk => 'walk',
    ReminderType.waterQuality => 'water_quality',
    ReminderType.lightingCheck => 'lighting_check',
    ReminderType.custom => 'custom',
  };

  static ReminderType fromPersistenceCode(String code) {
    for (final value in ReminderType.values) {
      if (value.persistenceCode == code) {
        return value;
      }
    }
    throw FormatException('未知的提醒类型代码：$code');
  }
}

class PetReminder {
  PetReminder({
    required this.id,
    required this.petId,
    ReminderType? reminderType,
    String? type,
    required this.title,
    DateTime? scheduledAt,
    DateTime? dueAt,
    CareRepeatRule? repeatRule,
    String? scheduleLabel,
    this.isEnabled = true,
    this.isPinned = false,
    this.isImportant = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : reminderType =
           reminderType ??
           ReminderType.values.cast<ReminderType?>().firstWhere(
             (value) => value?.persistenceCode == type,
             orElse: () => ReminderType.custom,
           )!,
       scheduledAt = (scheduledAt ?? dueAt!).toLocal(),
       repeatRule = repeatRule ?? _repeatRuleFromLegacyLabel(scheduleLabel),
       createdAt = (createdAt ?? scheduledAt ?? dueAt!).toLocal(),
       updatedAt = (updatedAt ?? createdAt ?? scheduledAt ?? dueAt!).toLocal();

  final String id;
  final String petId;
  final ReminderType reminderType;
  final String title;
  final DateTime scheduledAt;
  final CareRepeatRule repeatRule;
  final bool isEnabled;
  final bool isPinned;
  final bool isImportant;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  String get type => reminderType.persistenceCode;
  DateTime get dueAt => scheduledAt;
  String get scheduleLabel => repeatRule.label;

  PetReminder copyWith({
    String? title,
    DateTime? scheduledAt,
    DateTime? dueAt,
    CareRepeatRule? repeatRule,
    bool? isEnabled,
    bool? isPinned,
    bool? isImportant,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) {
    return PetReminder(
      id: id,
      petId: petId,
      reminderType: reminderType,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? dueAt ?? this.scheduledAt,
      repeatRule: repeatRule ?? this.repeatRule,
      isEnabled: isEnabled ?? this.isEnabled,
      isPinned: isPinned ?? this.isPinned,
      isImportant: isImportant ?? this.isImportant,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }
}

CareRepeatRule _repeatRuleFromLegacyLabel(String? label) {
  if (label == '每天') return const CareRepeatRule.daily();
  final days = RegExp(r'^\u6bcf (\d+) \u5929$').firstMatch(label ?? '');
  if (days != null) return CareRepeatRule.everyNDays(int.parse(days.group(1)!));
  if (label == '每周') return CareRepeatRule.weekly({DateTime.monday});
  return const CareRepeatRule.once();
}
