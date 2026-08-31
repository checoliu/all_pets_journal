import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/persistence/persistence_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../models/pet.dart';
import '../media/pet_photo_picker.dart';
import 'persisted_pet_avatar.dart';

class PetPhotoActionAvatar extends ConsumerStatefulWidget {
  const PetPhotoActionAvatar({
    required this.pet,
    this.size = 56,
    this.showBorder = true,
    this.enabled = true,
    super.key,
  });

  final Pet pet;
  final double size;
  final bool showBorder;
  final bool enabled;

  @override
  ConsumerState<PetPhotoActionAvatar> createState() =>
      _PetPhotoActionAvatarState();
}

class _PetPhotoActionAvatarState extends ConsumerState<PetPhotoActionAvatar> {
  bool _isWorking = false;

  Future<void> _handleTap() async {
    if (_isWorking || !widget.enabled) return;
    if (widget.pet.avatarMediaId == null) {
      await _replacePhoto();
      return;
    }
    final action = await showModalBottomSheet<_PetPhotoAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.warmSurface,
            borderRadius: AppRadius.large,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                key: const Key('replace-pet-photo-action'),
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('更换照片'),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_PetPhotoAction.replace),
              ),
              ListTile(
                key: const Key('remove-pet-photo-action'),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: const Text(
                  '移除照片',
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: () =>
                    Navigator.of(sheetContext).pop(_PetPhotoAction.remove),
              ),
              ListTile(
                key: const Key('cancel-pet-photo-action'),
                title: const Center(child: Text('取消')),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case _PetPhotoAction.replace:
        await _replacePhoto();
      case _PetPhotoAction.remove:
        await _removePhoto();
      case null:
        return;
    }
  }

  Future<void> _replacePhoto() async {
    setState(() => _isWorking = true);
    try {
      final result = await ref
          .read(petPhotoActionServiceProvider)
          .selectAndReplacePhoto(widget.pet);
      if (!mounted || result == null) return;
      showAppSuccessFeedback(context, '已更新${widget.pet.name}的照片');
    } on PetPhotoPickerException catch (error) {
      if (mounted) _showError(error.message);
    } on Object {
      if (mounted) _showError('照片没有保存成功，请稍后重试。');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _isWorking = true);
    try {
      await ref.read(petPhotoActionServiceProvider).removePhoto(widget.pet);
      if (!mounted) return;
      showAppSuccessFeedback(context, '已移除${widget.pet.name}的照片');
    } on Object {
      if (mounted) _showError('照片没有移除成功，请稍后重试。');
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(petPhotoActionServiceProvider);
    return PersistedPetAvatar(
      pet: widget.pet,
      size: widget.size,
      showBorder: widget.showBorder,
      onAddPhoto: widget.enabled && actions.isSupported && !_isWorking
          ? _handleTap
          : null,
    );
  }
}

enum _PetPhotoAction { replace, remove }
