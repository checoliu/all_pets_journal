import '../../../models/care_task.dart';

class RepeatRuleColumns {
  const RepeatRuleColumns({
    required this.kind,
    this.intervalDays,
    this.weekdaysMask,
    this.monthDay,
  });

  final String kind;
  final int? intervalDays;
  final int? weekdaysMask;
  final int? monthDay;
}

RepeatRuleColumns repeatRuleToColumns(CareRepeatRule? rule) {
  final value = rule ?? const CareRepeatRule.once();
  return RepeatRuleColumns(
    kind: value.persistenceCode,
    intervalDays: value.frequency == CareRepeatFrequency.everyNDays
        ? value.intervalDays
        : null,
    weekdaysMask: value.frequency == CareRepeatFrequency.weekly
        ? weekdaysToMask(value.weekdays)
        : null,
    monthDay: value.frequency == CareRepeatFrequency.monthly
        ? value.monthDay
        : null,
  );
}

CareRepeatRule repeatRuleFromColumns({
  required String kind,
  int? intervalDays,
  int? weekdaysMask,
  int? monthDay,
}) => switch (kind) {
  'once' => const CareRepeatRule.once(),
  'daily' => const CareRepeatRule.daily(),
  'every_n_days' when intervalDays != null => CareRepeatRule.everyNDays(
    intervalDays,
  ),
  'weekly' when weekdaysMask != null => CareRepeatRule.weekly(
    maskToWeekdays(weekdaysMask),
  ),
  'monthly' when monthDay != null => CareRepeatRule.monthly(monthDay),
  _ => throw FormatException('无效的重复规则：$kind'),
};

int weekdaysToMask(Set<int> weekdays) {
  if (weekdays.isEmpty || weekdays.any((day) => day < 1 || day > 7)) {
    throw ArgumentError.value(weekdays, 'weekdays', '星期必须为 1 到 7');
  }
  var mask = 0;
  for (final weekday in weekdays) {
    mask |= 1 << (weekday - 1);
  }
  return mask;
}

Set<int> maskToWeekdays(int mask) {
  if (mask < 1 || mask > 127) {
    throw ArgumentError.value(mask, 'mask', '星期位图必须为 1 到 127');
  }
  return {
    for (var bit = 0; bit < 7; bit++)
      if (mask & (1 << bit) != 0) bit + 1,
  };
}
