import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_destructive_confirmation.dart';
import '../../core/widgets/app_feedback.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';
import 'widgets/pet_photo_action_avatar.dart';

class AllPetsPage extends ConsumerStatefulWidget {
  const AllPetsPage({super.key});

  @override
  ConsumerState<AllPetsPage> createState() => _AllPetsPageState();
}

class _AllPetsPageState extends ConsumerState<AllPetsPage> {
  final Set<String> _selectedIds = {};
  bool _isBatchMode = false;
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final petsAsync = ref.watch(petsProvider);
    final pets = petsAsync.value ?? const <Pet>[];
    final currentId = ref.watch(currentPetIdProvider);
    final activeIds = pets.map((pet) => pet.id).toSet();
    final visibleSelectedIds = _selectedIds.intersection(activeIds);
    return Scaffold(
      key: const Key('all-pets-page'),
      appBar: AppBar(
        title: const Text('全部宠物'),
        actions: [
          if (pets.isNotEmpty)
            TextButton(
              key: const Key('toggle-batch-pet-management'),
              onPressed: _isDeleting ? null : _toggleBatchMode,
              child: Text(_isBatchMode ? '完成' : '批量管理'),
            ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: petsAsync.isLoading
          ? const AppLoadingView(label: '正在读取宠物档案…')
          : petsAsync.hasError
          ? AppErrorState(
              message: '宠物档案没有加载成功，请稍后重试。',
              onRetry: () => ref.invalidate(petsProvider),
            )
          : ResponsivePage(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: _isBatchMode
                        ? '已选择 ${visibleSelectedIds.length} 个档案'
                        : '${pets.length} 个陪伴档案',
                    subtitle: _isBatchMode
                        ? '选择需要软删除的档案，最终操作需要手动输入确认短句。'
                        : '选择任意伙伴作为当前宠物，所有宠物级内容都会同步切换。',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (pets.isEmpty)
                    const AppCard(
                      child: AppEmptyState(
                        title: '还没有宠物档案',
                        message: '从页面底部添加第一位伙伴。',
                        icon: Icons.pets_outlined,
                      ),
                    ),
                  for (final pet in pets) ...[
                    _PetManagementCard(
                      pet: pet,
                      isCurrent: pet.id == currentId,
                      isBatchMode: _isBatchMode,
                      isSelected: visibleSelectedIds.contains(pet.id),
                      onTap: () => _handlePetTap(pet),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        key: const Key('all-pets-add-safe-area'),
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: _isBatchMode
                  ? FilledButton.icon(
                      key: const Key('batch-delete-pets-button'),
                      onPressed: visibleSelectedIds.isEmpty || _isDeleting
                          ? null
                          : _deleteSelectedPets,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(
                        _isDeleting
                            ? '正在删除…'
                            : '删除所选（${visibleSelectedIds.length}）',
                      ),
                    )
                  : Semantics(
                      button: true,
                      label: '添加新宠物',
                      excludeSemantics: true,
                      child: AppButton(
                        key: const Key('all-pets-add-button'),
                        label: '添加新宠物',
                        icon: Icons.add_rounded,
                        style: AppButtonStyle.outlined,
                        expand: true,
                        onPressed: () => _addPet(context),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _toggleBatchMode() {
    setState(() {
      _isBatchMode = !_isBatchMode;
      _selectedIds.clear();
    });
  }

  Future<void> _handlePetTap(Pet pet) async {
    if (_isBatchMode) {
      setState(() {
        if (!_selectedIds.add(pet.id)) _selectedIds.remove(pet.id);
      });
      return;
    }
    await ref.read(petMutationProvider.notifier).selectPet(pet.id);
    if (mounted) context.go('/home');
  }

  Future<void> _deleteSelectedPets() async {
    final pets = ref.read(petsProvider).value ?? const <Pet>[];
    final activeIds = pets.map((pet) => pet.id).toSet();
    final visibleSelectedIds = _selectedIds.intersection(activeIds);
    if (_isDeleting || visibleSelectedIds.isEmpty) return;
    final selected = pets
        .where((pet) => visibleSelectedIds.contains(pet.id))
        .toList(growable: false);
    if (selected.isEmpty) return;
    final confirmed = await showAppDestructiveConfirmation(
      context: context,
      title: '批量删除 ${selected.length} 个档案？',
      description: '所选档案将从日常界面隐藏，关联提醒停用，待完成照护任务取消。已完成的照护事实保持追加不可撤销。',
      confirmationPhrase: '本人确定批量删除这些档案',
      actionLabel: '删除所选档案',
      affectedItems: selected.map((pet) => pet.name).toList(),
    );
    if (!mounted || !confirmed) return;
    setState(() => _isDeleting = true);
    try {
      await ref
          .read(petMutationProvider.notifier)
          .deletePets(
            ids: visibleSelectedIds,
            operationId: ref.read(idGeneratorProvider).next('pet-batch-delete'),
          );
    } on Object {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showError('删除失败，原档案保持不变。');
      return;
    }
    if (!mounted) return;
    setState(() {
      _isDeleting = false;
      _isBatchMode = false;
      _selectedIds.clear();
    });
    showAppSuccessFeedback(context, '已删除 ${selected.length} 个宠物档案');
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _addPet(BuildContext context) async {
    final pet = await context.push<Pet>('/pets/select?origin=manage');
    if (!context.mounted || pet == null) return;
    showAppSuccessFeedback(context, '已添加${pet.name}');
  }
}

class _PetManagementCard extends StatelessWidget {
  const _PetManagementCard({
    required this.pet,
    required this.isCurrent,
    required this.isBatchMode,
    required this.isSelected,
    required this.onTap,
  });

  final Pet pet;
  final bool isCurrent;
  final bool isBatchMode;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: Key('manage-pet-${pet.id}'),
      onTap: onTap,
      color: isSelected ? AppColors.orangeSoft : AppColors.warmSurface,
      child: Row(
        children: [
          if (isBatchMode) ...[
            Checkbox(
              key: Key('batch-select-pet-${pet.id}'),
              value: isSelected,
              onChanged: (_) => onTap(),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          PetPhotoActionAvatar(
            key: Key('pet-photo-action-${pet.id}'),
            pet: pet,
            size: 72,
            enabled: !isBatchMode,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        pet.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const AppTag(label: '当前', color: AppColors.orangeSoft),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${pet.subtitle} · ${pet.currentMetric}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
            ),
          ),
          Icon(
            isBatchMode
                ? (isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined)
                : Icons.chevron_right_rounded,
            color: isSelected ? AppColors.orangeText : AppColors.inkMuted,
          ),
        ],
      ),
    );
  }
}
