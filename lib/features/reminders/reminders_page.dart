import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_labeled_field.dart';
import '../../core/widgets/app_scaled_icon.dart';
import '../../core/widgets/app_choice.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/demo_data_notice.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet_reminder.dart';
import '../../models/care_task.dart';
import '../care/providers/care_providers.dart';
import '../pets/widgets/persisted_pet_avatar.dart';
import 'providers/reminder_providers.dart';

class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  final Set<String> _processingReminderIds = {};
  final Set<String> _sessionCompletedReminderIds = {};
  bool _isNewReminderOpen = false;

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final reminders = ref.watch(currentPetRemindersProvider);
    final tasks = ref.watch(careLoopProvider).tasks;
    CareTask? actionableTaskFor(PetReminder reminder) {
      for (final task in tasks) {
        if (task.sourceReminderId == reminder.id &&
            (task.status == CareTaskStatus.pending ||
                task.status == CareTaskStatus.overdue)) {
          return task;
        }
      }
      return null;
    }

    bool isCompleted(PetReminder reminder) =>
        actionableTaskFor(reminder) == null &&
        (tasks.any(
              (task) =>
                  task.sourceReminderId == reminder.id &&
                  task.status == CareTaskStatus.completed,
            ) ||
            _sessionCompletedReminderIds.contains(reminder.id));
    final completedTaskCount = reminders.where(isCompleted).length;
    if (pet == null) {
      return const Scaffold(
        key: Key('reminders-page'),
        body: AppEmptyState(
          title: '还没有提醒对象',
          message: '请先添加宠物档案。',
          icon: Icons.pets_outlined,
        ),
      );
    }
    return Scaffold(
      key: const Key('reminders-page'),
      appBar: AppBar(title: const Text('提醒事项')),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: '${pet.name}的待办',
              subtitle: '按实际安排管理，不自动生成医疗周期。',
              trailing: PersistedPetAvatar(pet: pet, size: 48),
            ),
            const SizedBox(height: AppSpacing.sm),
            const DemoDataNotice(
              key: Key('reminder-demo-data-notice'),
              message: '提醒和照护结果保存在当前设备；目前不会发送系统通知。',
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppTag(label: '提醒 ${reminders.length}'),
                AppTag(
                  label: '关联任务已完成 $completedTaskCount',
                  color: AppColors.blueSoft,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (reminders.isEmpty)
              const AppCard(
                key: Key('reminder-empty-state'),
                child: AppEmptyState(
                  title: '还没有提醒',
                  message: '创建一条提醒，安排下一件需要留意的事情。',
                  icon: Icons.notifications_none_rounded,
                ),
              )
            else
              for (final reminder in reminders) ...[
                Builder(
                  builder: (context) {
                    final actionableTask = actionableTaskFor(reminder);
                    return _ReminderCard(
                      reminder: reminder,
                      isCompleted: isCompleted(reminder),
                      hasActionableTask: actionableTask != null,
                      isProcessing: _processingReminderIds.contains(
                        reminder.id,
                      ),
                      onCompleteTask: actionableTask == null
                          ? null
                          : () => _completeLinkedTask(reminder, actionableTask),
                      onMore: () => _showReminderActions(reminder),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('new-reminder-button'),
                onPressed: _showNewReminderDialog,
                icon: const Icon(Icons.add_rounded),
                label: const Text('新建提醒'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _completeLinkedTask(PetReminder reminder, CareTask task) async {
    if (_processingReminderIds.contains(reminder.id)) {
      return;
    }
    setState(() => _processingReminderIds.add(reminder.id));
    var saved = false;
    try {
      final result = await ref
          .read(careLoopProvider.notifier)
          .completeTaskPersisted(taskId: task.id);
      saved = result.isSuccess;
      if (saved && mounted) {
        _sessionCompletedReminderIds.add(reminder.id);
      }
    } catch (_) {
      saved = false;
    } finally {
      if (mounted) {
        setState(() => _processingReminderIds.remove(reminder.id));
      }
    }
    if (!mounted) {
      return;
    }
    if (!saved) {
      _showError('无法完成对应照护任务，请在“今日照护”中查看状态');
    } else {
      showAppSuccessFeedback(context, '已完成关联照护任务');
    }
  }

  Future<void> _showReminderActions(PetReminder reminder) async {
    final action = await AppChoiceSheet.show<String>(
      context: context,
      title: reminder.title,
      options: [
        AppChoiceOption(
          id: 'pin',
          value: 'pin',
          label: reminder.isPinned ? '取消置顶' : '置顶',
          icon: Icons.push_pin_outlined,
        ),
        AppChoiceOption(
          id: 'important',
          value: 'important',
          label: reminder.isImportant ? '取消重要' : '标为重要',
          icon: Icons.star_outline_rounded,
        ),
        const AppChoiceOption(
          id: 'edit',
          value: 'edit',
          label: '编辑提醒',
          icon: Icons.edit_outlined,
        ),
        const AppChoiceOption(
          id: 'delete',
          value: 'delete',
          label: '删除提醒',
          icon: Icons.delete_outline_rounded,
        ),
      ],
    );
    if (!mounted || action == null) {
      return;
    }
    switch (action) {
      case 'pin':
        if (!await ref
            .read(reminderListProvider.notifier)
            .togglePinned(reminder.id)) {
          _showError('无法更新置顶状态，请重试');
        }
        break;
      case 'important':
        if (!await ref
            .read(reminderListProvider.notifier)
            .toggleImportant(reminder.id)) {
          _showError('无法更新重要状态，请重试');
        }
        break;
      case 'edit':
        await _showEditReminderDialog(reminder);
        break;
      case 'delete':
        await _confirmDelete(reminder);
        break;
    }
  }

  Future<void> _showEditReminderDialog(PetReminder reminder) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _NewReminderDialog(
        initialTitle: reminder.title,
        initialDueAt: reminder.dueAt,
        selectDate: ref.read(reminderDatePickerProvider),
        selectTime: ref.read(reminderTimePickerProvider),
        isEditing: true,
        onSave: (title, dueAt) async => ref
            .read(reminderListProvider.notifier)
            .update(id: reminder.id, title: title, dueAt: dueAt),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    showAppSuccessFeedback(context, '提醒内容已更新');
  }

  Future<void> _confirmDelete(PetReminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('delete-reminder-dialog'),
        title: const Text('删除提醒？'),
        content: Text('“${reminder.title}”删除后将从当前提醒列表移除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const Key('confirm-delete-reminder'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) {
      return;
    }
    if (!await ref.read(reminderListProvider.notifier).delete(reminder.id)) {
      _showError('删除失败，请重试');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _showNewReminderDialog() async {
    if (_isNewReminderOpen || !mounted) {
      return;
    }
    _isNewReminderOpen = true;
    final petId = ref.read(currentPetIdProvider);
    if (petId == null) {
      _isNewReminderOpen = false;
      _showError('请先添加宠物档案');
      return;
    }
    bool? created;
    try {
      created = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => _NewReminderDialog(
          initialDueAt: ref
              .read(reminderClockProvider)()
              .add(const Duration(hours: 1)),
          selectDate: ref.read(reminderDatePickerProvider),
          selectTime: ref.read(reminderTimePickerProvider),
          onSave: (title, dueAt) async {
            if (!mounted) {
              return false;
            }
            return ref
                .read(reminderListProvider.notifier)
                .create(petId: petId, title: title, dueAt: dueAt);
          },
        ),
      );
    } finally {
      _isNewReminderOpen = false;
    }
    if (!mounted || created != true) {
      return;
    }
    showAppSuccessFeedback(context, '已加入当前提醒列表');
  }
}

class _NewReminderDialog extends StatefulWidget {
  const _NewReminderDialog({
    required this.onSave,
    required this.initialDueAt,
    required this.selectDate,
    required this.selectTime,
    this.initialTitle,
    this.isEditing = false,
  });

  final Future<bool> Function(String title, DateTime dueAt) onSave;
  final DateTime initialDueAt;
  final ReminderDatePicker selectDate;
  final ReminderTimePicker selectTime;
  final String? initialTitle;
  final bool isEditing;

  @override
  State<_NewReminderDialog> createState() => _NewReminderDialogState();
}

class _NewReminderDialogState extends State<_NewReminderDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late DateTime _dueAt;
  final _titleFocusNode = FocusNode();
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _dueAt = widget.initialDueAt.toLocal();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    _titleFocusNode.unfocus();

    try {
      final saved = await widget.onSave(_titleController.text.trim(), _dueAt);
      if (!mounted) {
        return;
      }
      if (!saved) {
        setState(() {
          _isSubmitting = false;
          _submitError = '暂时无法保存，请重试';
        });
        return;
      }
      Navigator.of(context).pop(true);
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _submitError = '保存失败，请稍后重试';
      });
    }
  }

  void _cancel() {
    if (_isSubmitting) {
      return;
    }
    Navigator.of(context).pop(false);
  }

  Future<void> _selectDueAt() async {
    if (_isSubmitting) {
      return;
    }
    _titleFocusNode.unfocus();
    final selectedDate = await widget.selectDate(
      context,
      DateTime(_dueAt.year, _dueAt.month, _dueAt.day),
    );
    if (!mounted || selectedDate == null) {
      return;
    }
    final selectedTime = await widget.selectTime(
      context,
      TimeOfDay.fromDateTime(_dueAt),
    );
    if (!mounted || selectedTime == null) {
      return;
    }
    setState(() {
      _dueAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: Key(
        widget.isEditing ? 'edit-reminder-dialog' : 'new-reminder-dialog',
      ),
      title: Text(widget.isEditing ? '编辑提醒' : '新建提醒'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppLabeledField(
                label: '提醒名称',
                child: TextFormField(
                  key: Key(
                    widget.isEditing
                        ? 'edit-reminder-title-field'
                        : 'new-reminder-title-field',
                  ),
                  controller: _titleController,
                  focusNode: _titleFocusNode,
                  autofocus: true,
                  maxLength: 60,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(hintText: '例如：检查饮水'),
                  validator: (value) {
                    final title = value?.trim() ?? '';
                    if (title.isEmpty) {
                      return '请输入提醒名称';
                    }
                    if (title.length > 60) {
                      return '提醒名称不能超过 60 个字符';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                key: const Key('reminder-due-at-field'),
                semanticLabel: '修改提醒日期和时间',
                onTap: _isSubmitting ? null : _selectDueAt,
                child: Row(
                  children: [
                    const AppScaledIcon(
                      Icons.schedule_rounded,
                      color: AppColors.blueText,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '提醒时间',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.inkMuted),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            _reminderDateTimeLabel(_dueAt),
                            key: const Key('reminder-due-at-label'),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const AppScaledIcon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _submitError!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('cancel-new-reminder'),
          onPressed: _isSubmitting ? null : _cancel,
          child: const Text('取消'),
        ),
        FilledButton(
          key: Key(
            widget.isEditing ? 'save-edit-reminder' : 'save-new-reminder',
          ),
          onPressed: _isSubmitting ? null : _submit,
          child: Text(_isSubmitting ? '保存中…' : '保存'),
        ),
      ],
    );
  }
}

String _reminderDateTimeLabel(DateTime value) =>
    '${value.year}年${value.month}月${value.day}日 '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.isCompleted,
    required this.hasActionableTask,
    required this.isProcessing,
    required this.onCompleteTask,
    required this.onMore,
  });

  final PetReminder reminder;
  final bool isCompleted;
  final bool hasActionableTask;
  final bool isProcessing;
  final VoidCallback? onCompleteTask;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final completed = isCompleted;
    return AnimatedOpacity(
      key: Key('reminder-card-${reminder.id}'),
      duration: const Duration(milliseconds: 180),
      opacity: completed ? 0.62 : 1,
      child: AppCard(
        color: completed ? AppColors.cream : AppColors.warmSurface,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: completed
              ? const Tooltip(
                  message: '关联照护任务已完成，完成事实不可撤销',
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.greenText,
                  ),
                )
              : IconButton(
                  key: Key('complete-reminder-task-${reminder.id}'),
                  tooltip: hasActionableTask ? '完成关联照护任务' : '暂无可完成的照护任务',
                  onPressed: isProcessing || !hasActionableTask
                      ? null
                      : onCompleteTask,
                  icon: const Icon(Icons.circle_outlined),
                ),
          title: Row(
            children: [
              Expanded(
                child: AnimatedDefaultTextStyle(
                  key: Key('reminder-title-style-${reminder.id}'),
                  duration: const Duration(milliseconds: 180),
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    decoration: completed ? TextDecoration.lineThrough : null,
                    color: completed ? AppColors.inkMuted : AppColors.ink,
                  ),
                  child: Text(reminder.title),
                ),
              ),
              if (reminder.isPinned) ...[
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.push_pin_rounded,
                  key: Key('reminder-pinned-indicator'),
                  size: 16,
                  color: AppColors.greenText,
                ),
              ],
              if (reminder.isImportant) ...[
                const SizedBox(width: AppSpacing.xs),
                const AppTag(
                  label: '重要',
                  icon: Icons.star_rounded,
                  color: AppColors.orangeSoft,
                ),
              ],
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${reminder.dueAt.month}月${reminder.dueAt.day}日 '
                '${reminder.dueAt.hour.toString().padLeft(2, '0')}:'
                '${reminder.dueAt.minute.toString().padLeft(2, '0')}'
                ' · ${reminder.scheduleLabel}',
              ),
              if (!completed && !hasActionableTask) const Text('暂无可完成的照护任务'),
            ],
          ),
          trailing: IconButton(
            key: Key('reminder-more-${reminder.id}'),
            tooltip: '更多操作',
            onPressed: isProcessing ? null : onMore,
            icon: const AppScaledIcon(Icons.more_horiz_rounded),
          ),
        ),
      ),
    );
  }
}
