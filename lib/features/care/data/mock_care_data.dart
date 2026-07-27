import '../../../models/care_completion.dart';
import '../../../models/care_task.dart';
import '../../../models/pet_record.dart';

class CareDemoSeed {
  const CareDemoSeed({
    required this.tasks,
    required this.completions,
    required this.records,
  });

  final List<CareTask> tasks;
  final List<CareCompletion> completions;
  final List<PetRecord> records;
}

CareDemoSeed buildCareDemoSeed(DateTime now) {
  final day = DateTime(now.year, now.month, now.day);
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  CareTask task({
    required String id,
    required String petId,
    required String title,
    required CareTaskType type,
    required DateTime scheduledAt,
    required PetRecordType recordType,
    CareRepeatRule repeatRule = const CareRepeatRule.daily(),
    CareTaskStatus status = CareTaskStatus.pending,
    CareTaskPriority priority = CareTaskPriority.normal,
    Duration dueWindow = const Duration(minutes: 45),
    String? skipReason,
    String? resolvedBy,
    DateTime? resolvedAt,
  }) {
    return CareTask(
      id: id,
      petId: petId,
      title: title,
      taskType: type,
      scheduledAt: scheduledAt,
      dueAt: scheduledAt.add(dueWindow),
      repeatRule: repeatRule,
      status: status,
      priority: priority,
      sourceReminderId: 'demo-$id',
      generatedRecordType: recordType,
      createdAt: day.subtract(const Duration(days: 3)),
      updatedAt: resolvedAt ?? day.subtract(const Duration(days: 3)),
      skipReason: skipReason,
      resolvedBy: resolvedBy,
      resolvedAt: resolvedAt,
    );
  }

  final catBreakfastCompletedAt = at(8, 12);
  final dogWalkSkippedAt = at(7, 20);
  final tasks = <CareTask>[
    task(
      id: 'care-cat-breakfast',
      petId: 'pet-cat',
      title: '早餐',
      type: CareTaskType.feeding,
      scheduledAt: at(8),
      recordType: PetRecordType.feeding,
      status: CareTaskStatus.completed,
      resolvedBy: '我',
      resolvedAt: catBreakfastCompletedAt,
    ),
    task(
      id: 'care-cat-water',
      petId: 'pet-cat',
      title: '饮水检查',
      type: CareTaskType.drinking,
      scheduledAt: at(9),
      recordType: PetRecordType.drinking,
    ),
    task(
      id: 'care-cat-litter',
      petId: 'pet-cat',
      title: '猫砂盆观察',
      type: CareTaskType.eliminationObservation,
      scheduledAt: at(18),
      recordType: PetRecordType.elimination,
    ),
    task(
      id: 'care-cat-deworming',
      petId: 'pet-cat',
      title: '驱虫提醒',
      type: CareTaskType.deworming,
      scheduledAt: at(20),
      recordType: PetRecordType.deworming,
      repeatRule: const CareRepeatRule.once(),
      priority: CareTaskPriority.high,
    ),
    task(
      id: 'care-dog-breakfast',
      petId: 'pet-dog',
      title: '早餐',
      type: CareTaskType.feeding,
      scheduledAt: at(8, 15),
      recordType: PetRecordType.feeding,
    ),
    task(
      id: 'care-dog-walk',
      petId: 'pet-dog',
      title: '傍晚散步',
      type: CareTaskType.walk,
      scheduledAt: at(18, 30),
      recordType: PetRecordType.walk,
      status: CareTaskStatus.skipped,
      skipReason: '天气不适合外出',
      resolvedBy: '我',
      resolvedAt: dogWalkSkippedAt,
    ),
    task(
      id: 'care-dog-water',
      petId: 'pet-dog',
      title: '饮水检查',
      type: CareTaskType.drinking,
      scheduledAt: at(12),
      recordType: PetRecordType.drinking,
    ),
    task(
      id: 'care-dog-weight',
      petId: 'pet-dog',
      title: '体重记录',
      type: CareTaskType.weight,
      scheduledAt: at(19),
      recordType: PetRecordType.weight,
      repeatRule: const CareRepeatRule.everyNDays(7),
    ),
    task(
      id: 'care-bird-water',
      petId: 'pet-bird',
      title: '更换饮水',
      type: CareTaskType.drinking,
      scheduledAt: at(8),
      recordType: PetRecordType.drinking,
    ),
    task(
      id: 'care-bird-food',
      petId: 'pet-bird',
      title: '补充鸟粮',
      type: CareTaskType.feeding,
      scheduledAt: at(8, 10),
      recordType: PetRecordType.feeding,
    ),
    task(
      id: 'care-bird-cleaning',
      petId: 'pet-bird',
      title: '鸟笼清洁',
      type: CareTaskType.cageCleaning,
      scheduledAt: at(16),
      recordType: PetRecordType.cageCleaning,
      repeatRule: const CareRepeatRule.everyNDays(3),
    ),
    task(
      id: 'care-bird-observation',
      petId: 'pet-bird',
      title: '精神和粪便观察',
      type: CareTaskType.healthObservation,
      scheduledAt: at(19),
      recordType: PetRecordType.health,
    ),
    task(
      id: 'care-aquarium-food',
      petId: 'pet-aquarium',
      title: '喂食',
      type: CareTaskType.feeding,
      scheduledAt: at(9),
      recordType: PetRecordType.feeding,
    ),
    task(
      id: 'care-aquarium-temperature',
      petId: 'pet-aquarium',
      title: '水温记录',
      type: CareTaskType.waterTemperature,
      scheduledAt: at(9, 15),
      recordType: PetRecordType.waterTemperature,
    ),
    task(
      id: 'care-aquarium-quality',
      petId: 'pet-aquarium',
      title: '水质检查',
      type: CareTaskType.waterQuality,
      scheduledAt: at(17),
      recordType: PetRecordType.waterQuality,
      repeatRule: const CareRepeatRule.everyNDays(3),
    ),
    task(
      id: 'care-aquarium-water-change',
      petId: 'pet-aquarium',
      title: '换水任务',
      type: CareTaskType.waterChange,
      scheduledAt: at(17, 30),
      recordType: PetRecordType.waterChange,
      repeatRule: CareRepeatRule.weekly({DateTime.sunday}),
    ),
    task(
      id: 'care-reptile-temperature',
      petId: 'pet-reptile',
      title: '温区检查',
      type: CareTaskType.temperature,
      scheduledAt: at(9),
      recordType: PetRecordType.temperature,
    ),
    task(
      id: 'care-reptile-humidity',
      petId: 'pet-reptile',
      title: '湿度记录',
      type: CareTaskType.humidity,
      scheduledAt: at(9, 15),
      recordType: PetRecordType.humidity,
    ),
    task(
      id: 'care-reptile-feeding',
      petId: 'pet-reptile',
      title: '喂食',
      type: CareTaskType.feeding,
      scheduledAt: at(20),
      recordType: PetRecordType.feeding,
    ),
    task(
      id: 'care-reptile-light',
      petId: 'pet-reptile',
      title: '灯具检查',
      type: CareTaskType.lightingCheck,
      scheduledAt: at(20, 15),
      recordType: PetRecordType.lightingCheck,
    ),
    task(
      id: 'care-small-water',
      petId: 'pet-small',
      title: '补充饮水',
      type: CareTaskType.drinking,
      scheduledAt: at(8),
      recordType: PetRecordType.drinking,
    ),
    task(
      id: 'care-small-food',
      petId: 'pet-small',
      title: '喂食',
      type: CareTaskType.feeding,
      scheduledAt: at(20),
      recordType: PetRecordType.feeding,
    ),
    task(
      id: 'care-small-cleaning',
      petId: 'pet-small',
      title: '笼舍清洁',
      type: CareTaskType.cageCleaning,
      scheduledAt: at(18),
      recordType: PetRecordType.cageCleaning,
      repeatRule: const CareRepeatRule.everyNDays(3),
    ),
    task(
      id: 'care-small-activity',
      petId: 'pet-small',
      title: '活动状态观察',
      type: CareTaskType.activityObservation,
      scheduledAt: at(21),
      recordType: PetRecordType.activity,
    ),
  ];

  const recordId = 'care-record-cat-breakfast';
  final completions = [
    CareCompletion(
      id: 'completion-cat-breakfast',
      taskId: 'care-cat-breakfast',
      petId: 'pet-cat',
      completedBy: '我',
      completedAt: catBreakfastCompletedAt,
      note: '食欲正常',
      linkedRecordId: recordId,
    ),
  ];
  final records = [
    PetRecord(
      id: recordId,
      petId: 'pet-cat',
      type: PetRecordType.feeding,
      title: '完成：早餐',
      content: '食欲正常',
      occurredAt: catBreakfastCompletedAt,
    ),
  ];

  return CareDemoSeed(
    tasks: List.unmodifiable(tasks),
    completions: List.unmodifiable(completions),
    records: List.unmodifiable(records),
  );
}
