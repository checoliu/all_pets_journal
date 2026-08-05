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
import '../../data/mock/mock_data.dart';
import '../../data/mock/mock_providers.dart';
import '../settings/settings_section.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(currentPetProvider);
    final petsAsync = ref.watch(petsProvider);
    final pets = petsAsync.value ?? const [];
    if (petsAsync.isLoading || pet == null) {
      return const ColoredBox(
        key: Key('profile-page'),
        color: AppColors.warmWhite,
        child: AppLoadingView(label: '正在读取本地偏好…'),
      );
    }
    return ColoredBox(
      key: const Key('profile-page'),
      color: AppColors.warmWhite,
      child: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(title: '我的', subtitle: '账号、宠物与使用偏好'),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              showShadow: true,
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.blueSoft,
                    child: Icon(
                      Icons.person_rounded,
                      size: 32,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mockUser.displayName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          mockUser.email,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  const AppTag(label: '演示账号'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('宠物管理', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              onTap: () => context.push('/pets/manage'),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PetAvatar(pet: pet, size: 52),
                      Positioned(
                        right: -8,
                        bottom: -4,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: AppColors.warmSurface,
                          child: Text(
                            '${pets.length}',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '全部宠物',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '当前：${pet.name} · 共 ${pets.length} 个档案',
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
            const SizedBox(height: AppSpacing.lg),
            SettingsSection(
              onHelpAndFeedback: () => context.push('/help-feedback'),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: '退出演示账号',
              icon: Icons.logout_rounded,
              style: AppButtonStyle.outlined,
              expand: true,
              onPressed: () => context.go('/auth'),
            ),
          ],
        ),
      ),
    );
  }
}
