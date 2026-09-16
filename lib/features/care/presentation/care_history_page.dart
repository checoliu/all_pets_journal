import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/responsive_page.dart';
import '../../../core/widgets/status_views.dart';
import '../../../data/mock/mock_providers.dart';
import '../../../models/care_completion.dart';
import '../../../models/care_task.dart';
import '../../../models/pet.dart';

class CareHistoryPage extends ConsumerWidget {
  const CareHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(careHistoryTasksProvider);
    final pets = ref.watch(petsProvider).value ?? const <Pet>[];
    final petsById = <String, Pet>{for (final pet in pets) pet.id: pet};
    return Scaffold(
      key: const Key('care-history-page'),
      appBar: AppBar(title: const Text('照护历史')),
      body: ColoredBox(
        color: AppColors.warmWhite,
        child: ResponsivePage(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '保留完成、跳过与逾期状态，方便核对谁在何时做了什么。',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '照护历史保存在当前设备，不会自动同步到云端。',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (tasks.isEmpty)
                const AppCard(
                  child: AppEmptyState(
                    title: '还没有照护历史',
                    message: '完成或跳过今日任务后，会在这里留下记录。',
                    icon: Icons.history_rounded,
                  ),
                )
              else
                for (final task in tasks) ...[
                  _HistoryCard(
                    task: task,
                    pet: petsById[task.petId],
                    completion: ref.watch(
                      latestCareCompletionProvider(task.id),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.task,
    required this.pet,
    required this.completion,
  });

  final CareTask task;
  final Pet? pet;
  final CareCompletion? completion;

  @override
  Widget build(BuildContext context) {
    final eventAt =
        completion?.completedAt ??
        task.resolvedAt ??
        task.dueAt ??
        task.scheduledAt;
    final statusColor = switch (task.status) {
      CareTaskStatus.completed => AppColors.greenSoft,
      CareTaskStatus.skipped => AppColors.blueSoft,
      CareTaskStatus.overdue => AppColors.orangeSoft,
      _ => AppColors.warmWhite,
    };
    final executor = completion?.completedBy ?? task.resolvedBy;
    final note = completion?.note ?? task.skipReason;

    return AppCard(
      key: Key('care-history-${task.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${pet?.name ?? '已删除的宠物'} · ${task.title}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppTag(label: task.status.label, color: statusColor),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _dateTimeLabel(eventAt),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted),
          ),
          if (executor != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('执行人：$executor'),
          ],
          if (note != null && note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              task.status == CareTaskStatus.skipped ? '跳过原因：$note' : '备注：$note',
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            completion?.linkedRecordId == null ? '未生成关联记录' : '已生成关联记录',
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  static String _dateTimeLabel(DateTime value) =>
      '${value.year}年${value.month}月${value.day}日 '
      '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
