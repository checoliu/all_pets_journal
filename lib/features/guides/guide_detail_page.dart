import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_tag.dart';
import '../../core/widgets/pet_species_icon.dart';
import '../../core/widgets/responsive_page.dart';
import '../../core/widgets/status_views.dart';
import '../../data/mock/mock_providers.dart';
import '../../models/pet.dart';

class GuideDetailPage extends ConsumerWidget {
  const GuideDetailPage({required this.guideId, super.key});

  final String guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guide = ref.watch(guideByIdProvider(guideId));
    final pet = ref.watch(currentPetProvider);
    final isAllowed = guide != null && guide.species == pet?.species;

    return Scaffold(
      key: const Key('guide-detail-page'),
      appBar: AppBar(title: const Text('攻略详情')),
      body: !isAllowed
          ? ResponsivePage(
              child: AppErrorState(
                message: guide == null
                    ? '这篇攻略不存在或已经下线。'
                    : '这篇内容不适用于当前宠物，已为你拦截。',
                onRetry: () => context.go('/guides'),
              ),
            )
          : ResponsivePage(
              maxWidth: 760,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 220,
                    decoration: BoxDecoration(
                      color: Color(guide.coverColorValue),
                      borderRadius: AppRadius.large,
                    ),
                    child: PetSpeciesIcon(
                      species: guide.species,
                      size: 86,
                      color: AppColors.ink.withValues(alpha: 0.62),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      AppTag(
                        label: '适用于${guide.species.label}',
                        color: AppColors.orangeSoft,
                      ),
                      const AppTag(label: '本地示例内容'),
                      for (final tag in guide.tags) AppTag(label: tag),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    guide.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    guide.summary,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),
                  _GuideContent(content: guide.content),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: AppRadius.medium,
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.blueText,
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text('本攻略用于日常饲养记录，不替代专业兽医的诊断与治疗建议。')),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    '内容状态：本地示例，用于体验物种筛选与阅读流程；尚未进入正式内容审核与发布。',
                    key: const Key('guide-demo-status'),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: '返回攻略列表',
                    style: AppButtonStyle.outlined,
                    expand: true,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/guides'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _GuideContent extends StatelessWidget {
  const _GuideContent({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final blocks = content
        .split('\n\n')
        .map((block) => block.trim())
        .where((block) => block.isNotEmpty);
    return Column(
      key: const Key('guide-structured-content'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks) ...[
          if (block.startsWith('## '))
            Text(
              block.substring(3),
              style: Theme.of(context).textTheme.titleLarge,
            )
          else if (_isList(block))
            _GuideList(lines: block.split('\n'))
          else
            Text(
              block,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.65),
            ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  static bool _isList(String block) {
    final lines = block.split('\n');
    return lines.every(
      (line) => line.startsWith('- ') || RegExp(r'^\d+\. ').hasMatch(line),
    );
  }
}

class _GuideList extends StatelessWidget {
  const _GuideList({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.orangeSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    line.startsWith('- ') ? '•' : line.split('.').first,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    line.replaceFirst(RegExp(r'^(?:- |\d+\. )'), ''),
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
