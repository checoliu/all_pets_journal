import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_choice.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_labeled_field.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../data/mock/mock_providers.dart';
import '../../../models/care_task.dart';
import '../../../models/pet.dart';
import '../providers/care_providers.dart';

class TodayCareSection extends ConsumerWidget {
  const TodayCareSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPet = ref.watch(currentPetProvider);
    final tasks = ref.watch(todayCareTasksProvider);
    final scope = ref.watch(careTaskScopeProvider);
    final petsAsync = ref.watch(petsProvider);
    final petsById = <String, Pet>{
      for (final pet in petsAsync.value ?? const <Pet>[]) pet.id: pet,
    };
    final processingTaskIds = ref.watch(
      careLoopProvider.select((state) => state.processingTaskIds),
    );

    if (currentPet == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '今日照护',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              key: const Key('toggle-care-scope'),
              onPressed: () =>
                  ref.read(careTaskScopeProvider.notifier).toggle(),
              child: Text(scope == CareTaskScope.currentPet ? '全部宠物' : '当前宠物'),
            ),
          ],
        ),
        Text(
          scope == CareTaskScope.currentPet
              ? '仅显示${currentPet.name}的任务 · 保存在当前设备'
              : '正在查看全部宠物 · 保存在当前设备',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
        ),
        if (scope == CareTaskScope.allPets ||
            currentPet.species == PetSpecies.bird ||
            currentPet.species == PetSpecies.reptile) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '鸟类和爬宠任务仅用于验证通用软件流程，不代表普通可养结论或专业饲养建议。',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        _CareTaskList(
          tasks: [
            for (final task in tasks)
              if (petsById[task.petId] case final pet?)
                _ResolvedCareTask(task: task, pet: pet),
          ],
          processingTaskIds: processingTaskIds,
          onComplete: (resolvedTask) =>
              _confirmCompletion(context, ref, resolvedTask.task),
          onSkip: (resolvedTask) =>
              _confirmSkip(context, ref, resolvedTask.task),
        ),
      ],
    );
  }

  Future<void> _confirmCompletion(
    BuildContext context,
    WidgetRef ref,
    CareTask task,
  ) async {
    final pet = _resolveCurrentPet(ref, task.petId);
    if (pet == null) {
      _showUnavailablePetFeedback(context);
      return;
    }
    final result = await showDialog<CareActionResult>(
      context: context,
      builder: (dialogContext) => _CareCompletionDialog(
        pet: pet,
        task: task,
        onSubmit:
            ({required note, required force, required overrideReason}) async =>
                ref
                    .read(careLoopProvider.notifier)
                    .completeTaskPersisted(
                      taskId: task.id,
                      note: note,
                      force: force,
                      overrideReason: overrideReason,
                    ),
      ),
    );
    if (result == null || !context.mounted) {
      return;
    }
    _showCareSuccess(context, '已完成任务');
  }

  Future<void> _confirmSkip(
    BuildContext context,
    WidgetRef ref,
    CareTask task,
  ) async {
    if (!context.mounted) {
      return;
    }
    if (_resolveCurrentPet(ref, task.petId) == null) {
      _showUnavailablePetFeedback(context);
      return;
    }
    final result = await showDialog<CareActionResult>(
      context: context,
      builder: (dialogContext) => _CareSkipDialog(
        task: task,
        onSubmit: (reason) async => ref
            .read(careLoopProvider.notifier)
            .skipTaskPersisted(taskId: task.id, reason: reason),
      ),
    );
    if (result == null || !context.mounted) {
      return;
    }
    _showCareSuccess(context, '已跳过任务');
  }

  void _showCareSuccess(BuildContext context, String message) {
    showAppSuccessFeedback(context, message);
  }

  Pet? _resolveCurrentPet(WidgetRef ref, String petId) {
    for (final pet in ref.read(petsProvider).value ?? const <Pet>[]) {
      if (pet.id == petId) {
        return pet;
      }
    }
    return null;
  }

  void _showUnavailablePetFeedback(BuildContext context) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('宠物资料已不可用，无法处理此任务')));
  }
}

typedef _CompleteCareTask =
    Future<CareActionResult> Function({
      required String? note,
      required bool force,
      required String? overrideReason,
    });

class _CareCompletionDialog extends StatefulWidget {
  const _CareCompletionDialog({
    required this.pet,
    required this.task,
    required this.onSubmit,
  });

  final Pet pet;
  final CareTask task;
  final _CompleteCareTask onSubmit;

  @override
  State<_CareCompletionDialog> createState() => _CareCompletionDialogState();
}

class _CareCompletionDialogState extends State<_CareCompletionDialog> {
  final _noteController = TextEditingController();
  final _noteFocusNode = FocusNode();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final note = _noteController.text.trim();
    CareActionResult result;
    try {
      result = await widget.onSubmit(
        note: note.isEmpty ? null : note,
        force: false,
        overrideReason: null,
      );
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = '保存失败，请稍后重试';
      });
      return;
    }
    if (!mounted) {
      return;
    }
    if (result.outcome == CareActionOutcome.duplicateWarning &&
        result.warning != null) {
      setState(() => _isSubmitting = false);
      final overrideResult = await showDialog<CareActionResult>(
        context: context,
        builder: (dialogContext) => _CareOverrideDialog(
          warning: result.warning!,
          onSubmit: (overrideReason) => widget.onSubmit(
            note: note.isEmpty ? null : note,
            force: true,
            overrideReason: overrideReason,
          ),
        ),
      );
      if (!mounted || overrideResult == null) {
        return;
      }
      Navigator.of(context).pop(overrideResult);
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('complete-care-dialog'),
      title: const Text('确认完成'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.pet.name} · ${widget.task.title}'),
            const SizedBox(height: AppSpacing.xs),
            const Text('执行人：我'),
            const SizedBox(height: AppSpacing.md),
            AppLabeledField(
              label: '备注（选填）',
              labelKey: const Key('care-completion-note-label'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 68),
                child: TextField(
                  key: const Key('care-completion-note'),
                  controller: _noteController,
                  focusNode: _noteFocusNode,
                  enabled: !_isSubmitting,
                  maxLength: 120,
                  minLines: 1,
                  maxLines: 2,
                  textAlignVertical: TextAlignVertical.top,
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: '例如：状态正常',
                    isDense: true,
                    contentPadding: EdgeInsets.fromLTRB(12, 10, 12, 8),
                    hintStyle: TextStyle(fontSize: 13),
                    counterStyle: TextStyle(fontSize: 10, height: 1),
                  ),
                ),
              ),
            ),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                key: const Key('care-completion-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const Key('confirm-care-completion'),
          onPressed: _isSubmitting ? null : _submit,
          child: Text(_isSubmitting ? '保存中…' : '确认完成'),
        ),
      ],
    );
  }
}

class _CareOverrideDialog extends StatefulWidget {
  const _CareOverrideDialog({required this.warning, required this.onSubmit});

  final DuplicateCareWarning warning;
  final Future<CareActionResult> Function(String overrideReason) onSubmit;

  @override
  State<_CareOverrideDialog> createState() => _CareOverrideDialogState();
}

class _CareOverrideDialogState extends State<_CareOverrideDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _reasonFocusNode = FocusNode();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    _reasonFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    CareActionResult result;
    try {
      result = await widget.onSubmit(_reasonController.text.trim());
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = '保存失败，请稍后重试';
      });
      return;
    }
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('duplicate-care-warning-dialog'),
      title: const Text('请确认是否重复操作'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.warning.ruleLabel),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '上次完成：${_dateTimeLabel(widget.warning.lastCompletion.completedAt)}'
                ' · ${widget.warning.lastCompletion.completedBy}',
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '这是防误操作的产品默认规则，不代表兽医标准。',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              AppLabeledField(
                label: '继续原因（必填）',
                child: TextFormField(
                  key: const Key('care-override-reason'),
                  controller: _reasonController,
                  focusNode: _reasonFocusNode,
                  enabled: !_isSubmitting,
                  maxLength: 120,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? '请填写继续操作的原因'
                      : null,
                ),
              ),
              if (_errorMessage != null)
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const Key('confirm-care-override'),
          onPressed: _isSubmitting ? null : _submit,
          child: Text(_isSubmitting ? '保存中…' : '仍要继续'),
        ),
      ],
    );
  }
}

class _CareSkipDialog extends StatefulWidget {
  const _CareSkipDialog({required this.task, required this.onSubmit});

  final CareTask task;
  final Future<CareActionResult> Function(String reason) onSubmit;

  @override
  State<_CareSkipDialog> createState() => _CareSkipDialogState();
}

class _CareSkipDialogState extends State<_CareSkipDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _reasonFocusNode = FocusNode();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    _reasonFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    CareActionResult result;
    try {
      result = await widget.onSubmit(_reasonController.text.trim());
    } on Exception {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorMessage = '保存失败，请稍后重试';
      });
      return;
    }
    if (!mounted) {
      return;
    }
    if (result.isSuccess) {
      Navigator.of(context).pop(result);
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('skip-care-dialog'),
      title: Text('跳过“${widget.task.title}”'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLabeledField(
              label: '跳过原因（必填）',
              child: TextFormField(
                key: const Key('care-skip-reason'),
                controller: _reasonController,
                focusNode: _reasonFocusNode,
                enabled: !_isSubmitting,
                maxLength: 120,
                maxLines: 2,
                decoration: const InputDecoration(hintText: '例如：今日不适用或计划调整'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? '请选择或填写跳过原因' : null,
              ),
            ),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const Key('confirm-care-skip'),
          onPressed: _isSubmitting ? null : _submit,
          child: Text(_isSubmitting ? '保存中…' : '确认跳过'),
        ),
      ],
    );
  }
}

String _dateTimeLabel(DateTime value) =>
    '${value.month}月${value.day}日 '
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

class _CareTaskList extends StatelessWidget {
  const _CareTaskList({
    required this.tasks,
    required this.processingTaskIds,
    required this.onComplete,
    required this.onSkip,
  });

  final List<_ResolvedCareTask> tasks;
  final Set<String> processingTaskIds;
  final ValueChanged<_ResolvedCareTask> onComplete;
  final ValueChanged<_ResolvedCareTask> onSkip;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const AppCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(Icons.celebration_outlined, color: AppColors.green),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: Text('今天暂时没有照护任务')),
            ],
          ),
        ),
      );
    }
    return AppCard(
      child: Column(
        children: [
          for (var index = 0; index < tasks.length; index++) ...[
            _CareTaskTile(
              task: tasks[index].task,
              pet: tasks[index].pet,
              isProcessing: processingTaskIds.contains(tasks[index].task.id),
              onComplete: () => onComplete(tasks[index]),
              onSkip: () => onSkip(tasks[index]),
            ),
            if (index != tasks.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(),
              ),
          ],
        ],
      ),
    );
  }
}

class _ResolvedCareTask {
  const _ResolvedCareTask({required this.task, required this.pet});

  final CareTask task;
  final Pet pet;
}

class _CareTaskTile extends StatelessWidget {
  const _CareTaskTile({
    required this.task,
    required this.pet,
    required this.isProcessing,
    required this.onComplete,
    required this.onSkip,
  });

  final CareTask task;
  final Pet pet;
  final bool isProcessing;
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  bool get _isActionable =>
      task.status == CareTaskStatus.pending ||
      task.status == CareTaskStatus.overdue;

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.status == CareTaskStatus.completed;
    final statusColor = switch (task.status) {
      CareTaskStatus.completed => AppColors.greenSoft,
      CareTaskStatus.skipped => AppColors.blueSoft,
      CareTaskStatus.overdue => AppColors.orangeSoft,
      _ => AppColors.warmWhite,
    };
    return Opacity(
      opacity: isCompleted ? 0.68 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _taskIcon(task.taskType),
              color: task.status == CareTaskStatus.overdue
                  ? AppColors.orange
                  : AppColors.green,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: isCompleted ? AppColors.inkMuted : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${pet.name} · ${_timeLabel(task.scheduledAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xxs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    AppTag(label: task.status.label, color: statusColor),
                    if (task.status == CareTaskStatus.overdue)
                      const AppTag(label: '请尽快处理', color: AppColors.orangeSoft)
                    else if (task.priority == CareTaskPriority.high)
                      AppTag(
                        label: task.priority.label,
                        color: AppColors.orangeSoft,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (_isActionable)
            TextButton(
              key: Key('complete-task-${task.id}'),
              onPressed: isProcessing ? null : onComplete,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(isProcessing ? '保存中' : '完成'),
            ),
          if (_isActionable)
            IconButton(
              key: Key('task-menu-${task.id}'),
              tooltip: '更多操作',
              onPressed: isProcessing
                  ? null
                  : () async {
                      final action = await AppChoiceSheet.show<String>(
                        context: context,
                        title: task.title,
                        options: const [
                          AppChoiceOption(
                            id: 'skip',
                            value: 'skip',
                            label: '跳过任务',
                            icon: Icons.skip_next_rounded,
                          ),
                        ],
                      );
                      if (action == 'skip') {
                        onSkip();
                      }
                    },
              icon: const Icon(Icons.more_horiz_rounded),
            ),
        ],
      ),
    );
  }

  static String _timeLabel(DateTime value) =>
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';

  static IconData _taskIcon(CareTaskType type) => switch (type) {
    CareTaskType.feeding => Icons.restaurant_rounded,
    CareTaskType.drinking => Icons.water_drop_outlined,
    CareTaskType.walk => Icons.directions_walk_rounded,
    CareTaskType.weight => Icons.monitor_weight_outlined,
    CareTaskType.cageCleaning => Icons.cleaning_services_outlined,
    CareTaskType.waterTemperature ||
    CareTaskType.temperature => Icons.thermostat_rounded,
    CareTaskType.humidity ||
    CareTaskType.waterQuality => Icons.science_outlined,
    CareTaskType.lightingCheck => Icons.lightbulb_outline_rounded,
    CareTaskType.deworming ||
    CareTaskType.medication => Icons.health_and_safety_outlined,
    _ => Icons.checklist_rounded,
  };
}
