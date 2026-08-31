import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/pet_avatar.dart';
import '../../../models/pet.dart';
import '../../pets/widgets/persisted_pet_avatar.dart';

class XiaowanPetContextChip extends StatelessWidget {
  const XiaowanPetContextChip({
    required this.pet,
    this.photo,
    this.onClear,
    super.key,
  });

  final Pet pet;
  final ImageProvider<Object>? photo;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '小万当前宠物：${pet.name}',
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.xxs,
          AppSpacing.xs,
          AppSpacing.xxs,
        ),
        decoration: BoxDecoration(
          color: AppColors.orangeSoft,
          borderRadius: AppRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            photo == null
                ? PersistedPetAvatar(pet: pet, size: 30, showBorder: false)
                : PetAvatar(
                    pet: pet,
                    photo: photo,
                    size: 30,
                    showBorder: false,
                  ),
            const SizedBox(width: AppSpacing.xs),
            Text(pet.name, style: Theme.of(context).textTheme.labelLarge),
            if (onClear != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              IconButton(
                tooltip: '移除${pet.name}的上下文',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 17),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
