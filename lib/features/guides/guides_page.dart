import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_avatar.dart';
import '../../core/widgets/pet_species_icon.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/guide.dart';
import '../../models/pet.dart';

class GuidesPage extends ConsumerStatefulWidget {
  const GuidesPage({super.key});

  @override
  ConsumerState<GuidesPage> createState() => _GuidesPageState();
}

class _GuidesPageState extends ConsumerState<GuidesPage> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final pet = ref.watch(currentPetProvider);
    final guides = ref.watch(filteredGuidesProvider);
    final categories = ref.watch(filteredGuideCategoriesProvider);
    if (pet == null) {
      return const ColoredBox(
        key: Key('guides-page'),
        color: AppColors.warmWhite,
        child: AppEmptyState(
          title: '先添加宠物',
          message: '攻略会根据当前宠物的大类严格筛选。',
          icon: Icons.menu_book_outlined,
        ),
      );
    }
    final effectiveCategory =
        categories.any((category) => category.id == _selectedCategory)
        ? _selectedCategory
        : null;
    final visibleGuides = effectiveCategory == null
        ? guides
        : guides
              .where((guide) => guide.categoryId == effectiveCategory)
              .toList();

    return ColoredBox(
      key: const Key('guides-page'),
      color: AppColors.warmWhite,
      child: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: '饲养攻略',
              subtitle: '当前展示按${pet.name}物种筛选的本地示例内容',
              trailing: PetAvatar(pet: pet, size: 46),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: Color(pet.avatarColorValue).withValues(alpha: 0.25),
              child: Row(
                children: [
                  const Icon(Icons.tune_rounded, color: AppColors.orangeText),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '当前过滤：${pet.species.label} · ${pet.breed}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  AppTag(
                    key: const Key('guide-species-filter'),
                    label: pet.species.label,
                    color: AppColors.warmSurface,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('全部'),
                    selected: effectiveCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  for (final category in categories) ...[
                    const SizedBox(width: AppSpacing.xs),
                    ChoiceChip(
                      label: Text(category.name),
                      selected: effectiveCategory == category.id,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category.id),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '${visibleGuides.length} 篇本地示例',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (visibleGuides.isEmpty)
              const AppCard(
                key: Key('guides-empty-state'),
                child: AppEmptyState(
                  title: '暂无对应示例攻略',
                  message: '可以切换分类，或稍后再查看此物种的本地示例内容。',
                  icon: Icons.menu_book_outlined,
                ),
              )
            else
              for (final guide in visibleGuides) ...[
                _GuideCard(
                  guide: guide,
                  onTap: () => context.push('/guides/${guide.id}'),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide, required this.onTap});

  final GuideArticle guide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: Key('guide-card-${guide.id}'),
      semanticLabel: '查看示例攻略：${guide.title}',
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final cover = Container(
            width: compact ? double.infinity : 180,
            height: compact ? 132 : 150,
            decoration: BoxDecoration(
              color: Color(guide.coverColorValue),
              borderRadius: compact
                  ? const BorderRadius.vertical(top: Radius.circular(24))
                  : const BorderRadius.horizontal(left: Radius.circular(24)),
            ),
            child: PetSpeciesIcon(
              species: guide.species,
              size: 52,
              color: AppColors.ink.withValues(alpha: 0.62),
            ),
          );
          final body = Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  guide.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  guide.summary,
                  maxLines: compact ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    const AppTag(label: '本地示例'),
                    for (final tag in guide.tags) AppTag(label: tag),
                  ],
                ),
              ],
            ),
          );
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cover, body],
            );
          }
          return Row(
            children: [
              cover,
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}
