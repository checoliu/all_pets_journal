import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_avatar.dart';
import '../../core/widgets/responsive_page.dart';
import '../../data/mock/mock_providers.dart';

class RemindersPage extends ConsumerStatefulWidget {
  const RemindersPage({super.key});

  @override
  ConsumerState<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends ConsumerState<RemindersPage> {
  final Set<String> _completedIds = {};

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final reminders = ref.watch(currentPetRemindersProvider);
    return Scaffold(
      key: const Key('reminders-page'),
      appBar: AppBar(
        title: const Text('提醒事项'),
        actions: [
          IconButton(
            tooltip: '新建提醒',
            onPressed: _showNewReminderDialog,
            icon: const Icon(Icons.add_alert_outlined),
          ),
        ],
      ),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: '${pet.name}的待办',
              subtitle: '按实际安排管理，不自动生成医疗周期。',
              trailing: PetAvatar(pet: pet, size: 48),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppTag(label: '待完成 ${reminders.length - _completedIds.length}'),
                AppTag(
                  label: '已完成 ${_completedIds.length}',
                  color: AppColors.blueSoft,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final reminder in reminders) ...[
              AppCard(
                child: CheckboxListTile(
                  value: _completedIds.contains(reminder.id),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    reminder.title,
                    style: TextStyle(
                      decoration: _completedIds.contains(reminder.id)
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    '${reminder.dueAt.month}月${reminder.dueAt.day}日 '
                    '${reminder.dueAt.hour.toString().padLeft(2, '0')}:'
                    '${reminder.dueAt.minute.toString().padLeft(2, '0')}'
                    ' · ${reminder.scheduleLabel}',
                  ),
                  secondary: const CircleAvatar(
                    backgroundColor: AppColors.greenSoft,
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.green,
                    ),
                  ),
                  onChanged: (checked) {
                    setState(() {
                      if (checked ?? false) {
                        _completedIds.add(reminder.id);
                      } else {
                        _completedIds.remove(reminder.id);
                      }
                    });
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _showNewReminderDialog,
                icon: const Icon(Icons.add_rounded),
                label: const Text('新建模拟提醒'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showNewReminderDialog() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('新建模拟提醒'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '提醒名称',
            hintText: '例如：检查饮水',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('模拟提醒已创建，本阶段不会发送系统通知'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}
