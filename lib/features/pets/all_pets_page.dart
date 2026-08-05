import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_avatar.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';

class AllPetsPage extends ConsumerWidget {
  const AllPetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petsAsync = ref.watch(petsProvider);
    final pets = petsAsync.value ?? const <Pet>[];
    final currentId = ref.watch(currentPetIdProvider);
    return Scaffold(
      key: const Key('all-pets-page'),
      appBar: AppBar(title: const Text('全部宠物')),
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
                    title: '${pets.length} 个陪伴档案',
                    subtitle: '选择任意伙伴作为当前宠物，所有宠物级内容都会同步切换。',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final pet in pets) ...[
                    AppCard(
                      key: Key('manage-pet-${pet.id}'),
                      onTap: () async {
                        await ref
                            .read(petMutationProvider.notifier)
                            .selectPet(pet.id);
                        if (!context.mounted) {
                          return;
                        }
                        context.go('/home');
                      },
                      child: Row(
                        children: [
                          PetAvatar(pet: pet, size: 58),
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
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                    ),
                                    if (pet.id == currentId) ...[
                                      const SizedBox(width: AppSpacing.xs),
                                      const AppTag(
                                        label: '当前',
                                        color: AppColors.orangeSoft,
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  '${pet.subtitle} · ${pet.currentMetric}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.inkMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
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
              child: Semantics(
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

  Future<void> _addPet(BuildContext context) async {
    final pet = await context.push<Pet>('/pets/select?origin=manage');
    if (!context.mounted || pet == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('已添加${pet.name}')));
  }
}
