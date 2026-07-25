import 'package:flutter/material.dart';

import '../../models/pet.dart';
import '../theme/app_colors.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar({
    required this.pet,
    this.size = 56,
    this.showBorder = true,
    super.key,
  });

  final Pet pet;
  final double size;
  final bool showBorder;

  static IconData iconFor(PetSpecies species) => switch (species) {
    PetSpecies.cat => Icons.pets_rounded,
    PetSpecies.dog => Icons.cruelty_free_rounded,
    PetSpecies.bird => Icons.flutter_dash_rounded,
    PetSpecies.aquatic => Icons.water_rounded,
    PetSpecies.reptile => Icons.landscape_rounded,
    PetSpecies.smallPet => Icons.night_shelter_rounded,
    PetSpecies.other => Icons.favorite_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final background = Color(pet.avatarColorValue);
    return Semantics(
      label: '${pet.name}的头像',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: showBorder
              ? Border.all(color: AppColors.warmSurface, width: 3)
              : null,
        ),
        child: Icon(
          iconFor(pet.species),
          size: size * 0.48,
          color: AppColors.ink.withValues(alpha: 0.72),
        ),
      ),
    );
  }
}
