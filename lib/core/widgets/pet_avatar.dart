import 'package:flutter/material.dart';

import '../../models/pet.dart';
import 'pet_portrait.dart';

class PetAvatar extends StatelessWidget {
  const PetAvatar({
    required this.pet,
    this.size = 56,
    this.showBorder = true,
    this.photo,
    this.onAddPhoto,
    super.key,
  });

  final Pet pet;
  final double size;
  final bool showBorder;
  final ImageProvider<Object>? photo;
  final VoidCallback? onAddPhoto;

  @override
  Widget build(BuildContext context) {
    return PetPortrait(
      petName: pet.name,
      image: photo,
      size: size,
      showBorder: showBorder,
      onAddPhoto: onAddPhoto,
    );
  }
}
