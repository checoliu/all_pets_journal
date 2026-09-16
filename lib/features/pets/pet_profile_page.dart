import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';
import '../records/widgets/record_media_strip.dart';
import 'widgets/pet_photo_action_avatar.dart';

class PetProfilePage extends ConsumerWidget {
  const PetProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(currentPetProvider);
    final records = ref.watch(currentPetRecordsProvider);
    if (pet == null) {
      return const Scaffold(
        key: Key('pet-profile-page'),
        body: AppEmptyState(
          title: '宠物档案为空',
          message: '添加宠物后即可查看档案。',
          icon: Icons.pets_outlined,
        ),
      );
    }
    return Scaffold(
      key: const Key('pet-profile-page'),
      appBar: AppBar(
        title: const Text('宠物档案'),
        actions: [
          IconButton(
            key: const Key('edit-current-pet-button'),
            tooltip: '编辑宠物资料',
            onPressed: () => context.push('/pets/${pet.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCard(
              color: Color(pet.avatarColorValue).withValues(alpha: 0.32),
              showShadow: true,
              child: Row(
                children: [
                  PetPhotoActionAvatar(
                    key: const Key('profile-pet-photo-action'),
                    pet: pet,
                    size: 92,
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${pet.breed} · ${pet.ageLabel()}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            AppTag(label: pet.species.label),
                            AppTag(
                              label: pet.currentMetric,
                              color: AppColors.blueSoft,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('基础资料', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                children: [
                  _InfoRow(label: '性别', value: pet.gender.label),
                  _InfoRow(
                    label: '到家日期',
                    value: pet.arrivalDate == null
                        ? '未填写'
                        : '${pet.arrivalDate!.year}.${pet.arrivalDate!.month.toString().padLeft(2, '0')}.${pet.arrivalDate!.day.toString().padLeft(2, '0')}',
                  ),
                  _InfoRow(
                    label: '管理方式',
                    value: pet.managementUnit.label,
                    showDivider: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '${pet.species.label}专属资料',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < pet.speciesDetails.entries.length;
                    index++
                  )
                    _InfoRow(
                      label: pet.speciesDetails.entries.elementAt(index).key,
                      value: pet.speciesDetails.entries.elementAt(index).value,
                      showDivider:
                          index != pet.speciesDetails.entries.length - 1,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '成长时间轴',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/records/add'),
                  child: const Text('添加记录'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (records.isEmpty)
              const AppCard(
                key: Key('pet-profile-empty-history'),
                child: AppEmptyState(
                  title: '还没有成长记录',
                  message: '记录一次日常，它会出现在这里。',
                  icon: Icons.auto_stories_outlined,
                ),
              )
            else
              for (final record in records) ...[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.orangeSoft,
                            child: Icon(
                              Icons.auto_stories_outlined,
                              color: AppColors.orange,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                if (record.content.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xxs),
                                  Text(record.content),
                                ],
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${record.occurredAt.month}月${record.occurredAt.day}日 · ${record.displayTypeLabel}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium,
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
                const SizedBox(height: AppSpacing.sm),
              ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: '添加一条成长记录',
              icon: Icons.add_rounded,
              expand: true,
              onPressed: () => context.push('/records/add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(),
      ],
    );
  }
}
