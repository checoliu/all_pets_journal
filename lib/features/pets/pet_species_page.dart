import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/pet_species_icon.dart';
import '../../core/widgets/responsive_page.dart';
import '../../models/pet.dart';

class PetSpeciesPage extends StatelessWidget {
  const PetSpeciesPage({this.origin, super.key});

  final String? origin;

  static const supportedSpecies = [
    PetSpecies.cat,
    PetSpecies.dog,
    PetSpecies.bird,
    PetSpecies.aquatic,
    PetSpecies.reptile,
    PetSpecies.turtle,
    PetSpecies.rodent,
    PetSpecies.other,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('pet-species-page'),
      appBar: AppBar(title: const Text('添加宠物')),
      body: ResponsivePage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(
              title: '它是哪一类伙伴？',
              subtitle: '选择大类后，我们会展示适合它的资料字段与记录项目。',
            ),
            const SizedBox(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 3 : 2;
                final itemWidth =
                    (constraints.maxWidth - (columns - 1) * AppSpacing.md) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final species in supportedSpecies)
                      SizedBox(
                        width: itemWidth,
                        child: AppCard(
                          key: Key('species-${species.code}'),
                          onTap: () async {
                            final pet = await context.push<Pet>(
                              '/pets/add?species=${species.code}'
                              '&origin=${origin ?? 'direct'}',
                            );
                            if (pet != null && context.mounted) {
                              context.pop(pet);
                            }
                          },
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: _colorFor(species),
                                child: PetSpeciesIcon(
                                  species: species,
                                  semanticLabel: '${species.label}图标',
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                species.label,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              '暂不确定具体品种也没关系，之后可以继续完善。',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorFor(PetSpecies species) => switch (species) {
    PetSpecies.cat => const Color(0xFFF2C98B),
    PetSpecies.dog => const Color(0xFFE9A66F),
    PetSpecies.bird => const Color(0xFFF4D98B),
    PetSpecies.aquatic => const Color(0xFF9CCED8),
    PetSpecies.reptile => const Color(0xFFB8D5A3),
    PetSpecies.turtle => const Color(0xFFA9C9A2),
    PetSpecies.rodent => const Color(0xFFDDBA90),
    PetSpecies.other => AppColors.cream,
  };
}
