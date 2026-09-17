import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_scaled_icon.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet_record.dart';
import '../../models/pet_reminder.dart';
import '../pets/widgets/persisted_pet_avatar.dart';
import '../records/widgets/record_media_strip.dart';

final calendarClockProvider = Provider<DateTime Function()>((ref) {
  return () => DateTime.now().toLocal();
});

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = ref.read(calendarClockProvider)();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final records = ref.watch(currentPetRecordsProvider);
    final reminders = ref.watch(currentPetRemindersProvider);
    if (pet == null) {
      return const ColoredBox(
        key: Key('calendar-page'),
        color: AppColors.warmWhite,
        child: AppEmptyState(
          title: '还没有日历内容',
          message: '添加宠物后，这里会显示对应的记录与提醒。',
          icon: Icons.calendar_today_outlined,
        ),
      );
    }
    final selectedRecords = records
        .where((record) => _sameDay(record.occurredAt, _selectedDate))
        .toList();
    final selectedReminders = reminders
        .where((reminder) => _sameDay(reminder.dueAt, _selectedDate))
        .toList();

    return ColoredBox(
      key: const Key('calendar-page'),
      color: AppColors.warmWhite,
      child: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: '日历',
              subtitle: '${pet.name}的记录与提醒',
              trailing: PersistedPetAvatar(pet: pet, size: 44),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.greenSoft,
                    child: AppScaledIcon(
                      Icons.history_rounded,
                      color: AppColors.greenText,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('照护历史'),
                        Text(
                          '查看完成、跳过与逾期',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('open-care-history'),
                    onPressed: () => context.push('/care/history'),
                    child: const Text('查看'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: '上个月',
                        onPressed: () => _changeMonth(-1),
                        icon: const AppScaledIcon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Text(
                          '${_visibleMonth.year} 年 ${_visibleMonth.month} 月',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: '下个月',
                        onPressed: () => _changeMonth(1),
                        icon: const AppScaledIcon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      for (final label in ['一', '二', '三', '四', '五', '六', '日'])
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(label),
                            ),
                          ),
                        ),
                    ],
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cells = _calendarCells(_visibleMonth);
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cells.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: constraints.maxWidth >= 520
                              ? 1.25
                              : 0.88,
                        ),
                        itemBuilder: (context, index) {
                          final date = cells[index];
                          if (date == null) {
                            return const SizedBox.shrink();
                          }
                          final selected = _sameDay(date, _selectedDate);
                          final recordCount = records
                              .where(
                                (record) => _sameDay(record.occurredAt, date),
                              )
                              .length;
                          final reminderCount = reminders
                              .where(
                                (reminder) => _sameDay(reminder.dueAt, date),
                              )
                              .length;
                          final eventCount = recordCount + reminderCount;
                          return Semantics(
                            key: Key(
                              'calendar-day-${date.year}-${date.month}-${date.day}',
                            ),
                            label:
                                '${date.year}年${date.month}月${date.day}日'
                                '${selected ? '，已选择' : ''}'
                                '${eventCount > 0 ? '，$eventCount项记录' : ''}',
                            button: true,
                            selected: selected,
                            excludeSemantics: true,
                            child: InkWell(
                              borderRadius: AppRadius.small,
                              onTap: () => setState(() => _selectedDate = date),
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.orangeSoft
                                      : Colors.transparent,
                                  borderRadius: AppRadius.small,
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Text(
                                      '${date.day}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    if (eventCount > 0)
                                      Positioned(
                                        bottom: 4,
                                        left: 0,
                                        right: 0,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (recordCount > 0)
                                              const _EventDot(
                                                color: AppColors.orange,
                                              ),
                                            if (reminderCount > 0) ...[
                                              const SizedBox(width: 3),
                                              const _EventDot(
                                                color: AppColors.green,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton.icon(
                    onPressed: () {
                      final now = ref.read(calendarClockProvider)();
                      setState(() {
                        _visibleMonth = DateTime(now.year, now.month);
                        _selectedDate = DateTime(now.year, now.month, now.day);
                      });
                    },
                    icon: const AppScaledIcon(Icons.today_outlined),
                    label: const Text('回到今天'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedDate.month}月${_selectedDate.day}日',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => context.push('/records/add'),
                  icon: const AppScaledIcon(Icons.add_rounded),
                  label: const Text('添加记录'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (selectedRecords.isEmpty && selectedReminders.isEmpty)
              const AppCard(
                child: AppEmptyState(
                  title: '这一天很安静',
                  message: '还没有记录或提醒，可以添加一条日常。',
                  icon: Icons.calendar_today_outlined,
                ),
              )
            else ...[
              for (final reminder in selectedReminders)
                _CalendarReminderTile(reminder: reminder),
              for (final record in selectedRecords)
                _CalendarRecordTile(record: record),
            ],
          ],
        ),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static List<DateTime?> _calendarCells(DateTime month) {
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <DateTime?>[for (var i = 0; i < leading; i++) null];
    cells.addAll(
      List.generate(
        days,
        (index) => DateTime(month.year, month.month, index + 1),
      ),
    );
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }
}

class _EventDot extends StatelessWidget {
  const _EventDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CalendarReminderTile extends StatelessWidget {
  const _CalendarReminderTile({required this.reminder});

  final PetReminder reminder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.greenSoft,
              child: Icon(Icons.event_note_outlined, color: AppColors.green),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(reminder.title)),
            AppTag(label: reminder.scheduleLabel),
          ],
        ),
      ),
    );
  }
}

class _CalendarRecordTile extends StatelessWidget {
  const _CalendarRecordTile({required this.record});

  final PetRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.orangeSoft,
                  child: Icon(Icons.edit_note_rounded, color: AppColors.orange),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.title),
                      Text(
                        record.displayTypeLabel,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                if (record.valueLabel != null)
                  AppTag(label: record.valueLabel!),
              ],
            ),
            RecordMediaStrip(recordId: record.id),
          ],
        ),
      ),
    );
  }
}
