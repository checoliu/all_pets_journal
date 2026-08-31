import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/persistence_providers.dart';
import '../../../core/widgets/pet_avatar.dart';
import '../../../models/pet.dart';

class PersistedPetAvatar extends ConsumerWidget {
  const PersistedPetAvatar({
    required this.pet,
    this.size = 56,
    this.showBorder = true,
    this.onAddPhoto,
    super.key,
  });

  final Pet pet;
  final double size;
  final bool showBorder;
  final VoidCallback? onAddPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (pet.avatarMediaId == null) {
      return PetAvatar(
        pet: pet,
        size: size,
        showBorder: showBorder,
        onAddPhoto: onAddPhoto,
      );
    }
    final bytes = ref.watch(petAvatarBytesProvider(pet.avatarMediaId)).value;
    return PetAvatar(
      pet: pet,
      size: size,
      showBorder: showBorder,
      photo: bytes == null ? null : MemoryImage(bytes),
      onAddPhoto: onAddPhoto,
    );
  }
}
