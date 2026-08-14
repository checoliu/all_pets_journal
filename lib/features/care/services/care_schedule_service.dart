import '../../../models/care_task.dart';

class CareScheduleService {
  const CareScheduleService();

  CareTask? createNextTask(CareTask task, {required DateTime resolvedAt}) {
    final rule = task.repeatRule;
    if (rule == null || rule.frequency == CareRepeatFrequency.once) {
      return null;
    }

    final nextScheduledAt = _nextScheduledAt(
      task.scheduledAt,
      resolvedAt,
      rule,
    );
    if (nextScheduledAt == null) {
      return null;
    }

    final dueOffset = task.dueAt?.difference(task.scheduledAt);
    final nextDueAt = dueOffset == null ? null : nextScheduledAt.add(dueOffset);
    final sourceId = task.sourceReminderId ?? task.id;
    final localStamp =
        '${nextScheduledAt.year}'
        '${nextScheduledAt.month.toString().padLeft(2, '0')}'
        '${nextScheduledAt.day.toString().padLeft(2, '0')}'
        '${nextScheduledAt.hour.toString().padLeft(2, '0')}'
        '${nextScheduledAt.minute.toString().padLeft(2, '0')}'
        '${nextScheduledAt.second.toString().padLeft(2, '0')}';

    return CareTask(
      id: 'care-$sourceId-$localStamp',
      petId: task.petId,
      title: task.title,
      taskType: task.taskType,
      scheduledAt: nextScheduledAt,
      dueAt: nextDueAt,
      repeatRule: rule,
      status: CareTaskStatus.pending,
      priority: task.priority,
      sourceReminderId: sourceId,
      generatedRecordType: task.generatedRecordType,
      createdAt: resolvedAt,
      updatedAt: resolvedAt,
    );
  }

  DateTime? _nextScheduledAt(
    DateTime scheduledAt,
    DateTime resolvedAt,
    CareRepeatRule rule,
  ) {
    DateTime candidate;
    switch (rule.frequency) {
      case CareRepeatFrequency.once:
        return null;
      case CareRepeatFrequency.daily:
        candidate = _addCalendarDays(scheduledAt, 1);
        while (!candidate.isAfter(resolvedAt)) {
          candidate = _addCalendarDays(candidate, 1);
        }
        return candidate;
      case CareRepeatFrequency.everyNDays:
        final days = rule.intervalDays;
        if (days == null || days < 1) {
          throw ArgumentError.value(days, 'intervalDays', '必须大于 0');
        }
        candidate = _addCalendarDays(scheduledAt, days);
        while (!candidate.isAfter(resolvedAt)) {
          candidate = _addCalendarDays(candidate, days);
        }
        return candidate;
      case CareRepeatFrequency.weekly:
        if (rule.weekdays.isEmpty ||
            rule.weekdays.any((weekday) => weekday < 1 || weekday > 7)) {
          throw ArgumentError.value(
            rule.weekdays,
            'weekdays',
            '必须使用 1 到 7 的本地星期值',
          );
        }
        candidate = _addCalendarDays(scheduledAt, 1);
        while (!candidate.isAfter(resolvedAt) ||
            !rule.weekdays.contains(candidate.weekday)) {
          candidate = _addCalendarDays(candidate, 1);
        }
        return candidate;
      case CareRepeatFrequency.monthly:
        final anchor = rule.monthDay;
        if (anchor == null || anchor < 1 || anchor > 31) {
          throw ArgumentError.value(anchor, 'monthDay', '必须使用 1 到 31 的月度锚点');
        }
        candidate = _nextMonthly(scheduledAt, anchor);
        while (!candidate.isAfter(resolvedAt)) {
          candidate = _nextMonthly(candidate, anchor);
        }
        return candidate;
    }
  }

  DateTime _nextMonthly(DateTime value, int anchor) {
    final firstOfFollowingMonth = DateTime(
      value.year,
      value.month + 2,
      1,
      value.hour,
      value.minute,
      value.second,
    );
    final lastDay = firstOfFollowingMonth.subtract(const Duration(days: 1)).day;
    return DateTime(
      value.year,
      value.month + 1,
      anchor > lastDay ? lastDay : anchor,
      value.hour,
      value.minute,
      value.second,
    );
  }

  /// 使用设备本地时区的日历日运算，避免固定 24 小时造成夏令时漂移。
  DateTime _addCalendarDays(DateTime value, int days) => DateTime(
    value.year,
    value.month,
    value.day + days,
    value.hour,
    value.minute,
    value.second,
  );
}
