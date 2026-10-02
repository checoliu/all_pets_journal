import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_scaled_icon.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';
import '../pets/widgets/persisted_pet_avatar.dart';
import '../../models/pet_record.dart';
import '../care/presentation/today_care_section.dart';
import '../pets/widgets/pet_photo_action_avatar.dart';
import '../records/widgets/record_media_strip.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(currentPetProvider);
    final quickActions = ref.watch(currentQuickActionsProvider);
    final records = ref.watch(currentPetRecordsProvider);
    if (pet == null) {
      return const ColoredBox(
        key: Key('home-page'),
        color: AppColors.warmWhite,
        child: AppEmptyState(
          title: '还没有宠物档案',
          message: '先添加一只宠物，再开始今天的照护。',
          icon: Icons.pets_outlined,
        ),
      );
    }

    return ColoredBox(
      key: const Key('home-page'),
      color: AppColors.warmWhite,
      child: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(title: '今天也好好陪伴', subtitle: '记录一点点，时间会替你收藏。'),
            const SizedBox(height: AppSpacing.lg),
            _CurrentPetCard(
              pet: pet,
              onSwitch: () => _showPetSwitcher(context, ref),
            ),
            const SizedBox(height: AppSpacing.md),
            _EntryStrip(
              onProfile: () => context.push('/pets/profile'),
              onReminders: () => context.push('/reminders'),
              onPets: () => context.push('/pets/manage'),
            ),
            const SizedBox(height: AppSpacing.xl),
            const TodayCareSection(),
            const SizedBox(height: AppSpacing.xl),
            const _SectionTitle(title: '快速记录'),
            const SizedBox(height: AppSpacing.sm),
            _QuickActions(
              actions: quickActions,
              onTap: (action) => context.push(
                '/records/add?type=${Uri.encodeComponent(action)}',
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionTitle(
              title: '最近记录',
              action: '添加记录',
              onAction: () => context.push('/records/add'),
            ),
            const SizedBox(height: AppSpacing.sm),
            _RecentRecords(records: records),
          ],
        ),
      ),
    );
  }

  void _showPetSwitcher(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.warmSurface,
      builder: (sheetContext) => Consumer(
        builder: (sheetBodyContext, sheetRef, _) {
          final pets = sheetRef.watch(petsProvider).value ?? const <Pet>[];
          final currentId = sheetRef.watch(currentPetIdProvider);
          return FractionallySizedBox(
            heightFactor: 0.82,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ColoredBox(
                          key: const Key('pet-switcher-header'),
                          color: AppColors.warmSurface,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '切换当前宠物',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '首页、日历和提醒会同步切换；小万只会使用你明确选择的宠物与记录。',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: ClipRect(
                            clipBehavior: Clip.hardEdge,
                            child: Material(
                              key: const Key('pet-switcher-list-viewport'),
                              color: AppColors.warmSurface,
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                itemCount: pets.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.xs),
                                itemBuilder: (context, index) {
                                  final pet = pets[index];
                                  final selected = pet.id == currentId;
                                  return ListTile(
                                    key: Key('pet-option-${pet.id}'),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xxs,
                                    ),
                                    tileColor: selected
                                        ? AppColors.orangeSoft
                                        : AppColors.warmWhite,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: AppRadius.medium,
                                    ),
                                    leading: PersistedPetAvatar(
                                      pet: pet,
                                      size: 46,
                                    ),
                                    title: Text(pet.name),
                                    subtitle: Text(pet.subtitle),
                                    trailing: selected
                                        ? const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.orange,
                                          )
                                        : const Icon(
                                            Icons.chevron_right_rounded,
                                          ),
                                    onTap: () async {
                                      await sheetRef
                                          .read(petMutationProvider.notifier)
                                          .selectPet(pet.id);
                                      if (!sheetContext.mounted) {
                                        return;
                                      }
                                      Navigator.of(sheetContext).pop();
                                    },
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        ColoredBox(
                          key: const Key('pet-switcher-footer'),
                          color: AppColors.warmSurface,
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                key: const Key('switcher-add-pet-button'),
                                onPressed: () async {
                                  Navigator.of(sheetContext).pop();
                                  final pet = await context.push<Pet>(
                                    '/pets/select?origin=switcher',
                                  );
                                  if (!context.mounted || pet == null) {
                                    return;
                                  }
                                  showAppSuccessFeedback(
                                    context,
                                    '已添加并切换到${pet.name}',
                                  );
                                  _showPetSwitcher(context, ref);
                                },
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('添加新宠物'),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CurrentPetCard extends StatelessWidget {
  const _CurrentPetCard({required this.pet, required this.onSwitch});

  final Pet pet;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final cardColor = Color(pet.avatarColorValue).withValues(alpha: 0.35);
    return AppCard(
      key: const Key('current-pet-card'),
      color: cardColor,
      padding: const EdgeInsets.all(AppSpacing.lg),
      showShadow: true,
      child: Column(
        children: [
          Row(
            children: [
              PetPhotoActionAvatar(
                key: const Key('home-pet-photo-action'),
                pet: pet,
                size: 78,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${pet.breed} · ${pet.ageLabel()}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('pet-switch-button'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(48, 48),
                ),
                onPressed: onSwitch,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppScaledIcon(Icons.swap_horiz_rounded),
                    Text('切换', style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppTag(label: pet.species.label, color: AppColors.warmSurface),
                AppTag(
                  label: pet.currentMetric,
                  icon: Icons.monitor_weight_outlined,
                  color: AppColors.warmSurface,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryStrip extends StatelessWidget {
  const _EntryStrip({
    required this.onProfile,
    required this.onReminders,
    required this.onPets,
  });

  final VoidCallback onProfile;
  final VoidCallback onReminders;
  final VoidCallback onPets;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      child: Row(
        children: [
          Expanded(
            child: _EntryButton(
              key: const Key('open-pet-profile'),
              icon: Icons.badge_outlined,
              label: '宠物档案',
              onTap: onProfile,
            ),
          ),
          Expanded(
            child: _EntryButton(
              key: const Key('open-reminders'),
              icon: Icons.notifications_none_rounded,
              label: '提醒事项',
              onTap: onReminders,
            ),
          ),
          Expanded(
            child: _EntryButton(
              key: const Key('open-all-pets'),
              icon: Icons.pets_outlined,
              label: '全部宠物',
              onTap: onPets,
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryButton extends StatelessWidget {
  const _EntryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: AppRadius.medium,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppScaledIcon(icon, color: AppColors.orangeText),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.actions, required this.onTap});

  final List<String> actions;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 5 : 3;
        final width =
            (constraints.maxWidth - (columns - 1) * AppSpacing.sm) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final action in actions)
              SizedBox(
                width: width,
                child: AppCard(
                  key: Key('quick-action-$action'),
                  semanticLabel: '添加$action记录',
                  onTap: () => onTap(action),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.blueSoft,
                        child: AppScaledIcon(
                          _actionIcon(action),
                          baseSize: 20,
                          color: AppColors.blueText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        action,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static IconData _actionIcon(String label) {
    if (label.contains('喂食')) return Icons.restaurant_rounded;
    if (label.contains('饮水') || label.contains('换水')) {
      return Icons.water_drop_outlined;
    }
    if (label.contains('体重')) return Icons.monitor_weight_outlined;
    if (label.contains('排便')) return Icons.eco_outlined;
    if (label.contains('散步') || label.contains('活动')) {
      return Icons.directions_walk_rounded;
    }
    if (label.contains('温')) return Icons.thermostat_rounded;
    if (label.contains('湿度') || label.contains('水质')) {
      return Icons.science_outlined;
    }
    if (label.contains('清洁')) return Icons.cleaning_services_outlined;
    if (label.contains('羽') || label.contains('蜕皮')) {
      return Icons.auto_awesome_outlined;
    }
    if (label.contains('灯具')) return Icons.lightbulb_outline_rounded;
    if (label.contains('驱虫')) return Icons.health_and_safety_outlined;
    return Icons.add_rounded;
  }
}

class _RecentRecords extends StatelessWidget {
  const _RecentRecords({required this.records});

  final List<PetRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const AppCard(
        key: Key('home-records-empty-state'),
        child: AppEmptyState(
          title: '还没有最近记录',
          message: '添加一条记录后，会在这里显示最近的变化。',
          icon: Icons.edit_note_rounded,
        ),
      );
    }
    return AppCard(
      child: Column(
        children: [
          for (var index = 0; index < records.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.orangeSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _recordIcon(records[index].type),
                    color: AppColors.orangeText,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              records[index].title,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          if (records[index].valueLabel != null)
                            AppTag(label: records[index].valueLabel!),
                        ],
                      ),
                      if (records[index].content.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          records[index].content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                      ],
                      if (records[index].type == PetRecordType.custom) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          records[index].displayTypeLabel,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                      RecordMediaStrip(recordId: records[index].id),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${records[index].occurredAt.month}月${records[index].occurredAt.day}日',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (index != records.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(),
              ),
          ],
        ],
      ),
    );
  }

  static IconData _recordIcon(PetRecordType type) => switch (type) {
    PetRecordType.feeding => Icons.restaurant_rounded,
    PetRecordType.weight => Icons.monitor_weight_outlined,
    PetRecordType.walk => Icons.directions_walk_rounded,
    PetRecordType.waterQuality => Icons.science_outlined,
    PetRecordType.waterTemperature ||
    PetRecordType.temperature => Icons.thermostat_rounded,
    PetRecordType.shed || PetRecordType.molt => Icons.auto_awesome_outlined,
    PetRecordType.cageCleaning => Icons.cleaning_services_outlined,
    _ => Icons.edit_note_rounded,
  };
}
