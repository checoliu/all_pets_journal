import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/pet_portrait.dart';
import '../media/pending_pet_photo.dart';

class PetPhotoSetupCard extends StatelessWidget {
  const PetPhotoSetupCard({
    required this.isPicking,
    required this.pickerSupported,
    required this.onPick,
    required this.onRemove,
    this.onPreview,
    this.photo,
    this.existingImage,
    this.errorMessage,
    this.petName = '新伙伴',
    this.title = '先留一张它的照片',
    this.description,
    this.sectionKey = const Key('add-pet-photo-section'),
    super.key,
  });

  final PendingPetPhoto? photo;
  final bool isPicking;
  final bool pickerSupported;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final VoidCallback? onPreview;
  final ImageProvider<Object>? existingImage;
  final String? errorMessage;
  final String petName;
  final String title;
  final String? description;
  final Key sectionKey;

  @override
  Widget build(BuildContext context) {
    final displayImage = photo == null
        ? existingImage
        : MemoryImage(photo!.bytes);
    return AppCard(
      key: sectionKey,
      color: AppColors.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const AppTag(label: '可跳过', color: AppColors.warmSurface),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            description ??
                (pickerSupported
                    ? '照片会成为它的身份主视觉，仅复制一份到当前设备；暂时不上传云端。'
                    : '当前 Web 版本暂不支持保存本地照片，可以先完成其它资料。'),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: PetPortrait(
              key: photo == null
                  ? const Key('add-pet-empty-portrait')
                  : const Key('selected-pet-photo-preview'),
              petName: petName,
              image: displayImage,
              size: 112,
              onAddPhoto: pickerSupported && !isPicking ? onPick : null,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('pick-pet-photo-button'),
              onPressed: pickerSupported && !isPicking ? onPick : null,
              icon: isPicking
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_library_outlined),
              label: Text(
                isPicking
                    ? '正在读取…'
                    : displayImage == null
                    ? '从相册选择'
                    : '更换照片',
              ),
            ),
          ),
          if (displayImage != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Center(
              child: TextButton.icon(
                key: const Key('remove-selected-pet-photo'),
                onPressed: isPicking ? null : onRemove,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('移除照片'),
              ),
            ),
          ],
          if (errorMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              liveRegion: true,
              child: Text(
                errorMessage!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.danger),
              ),
            ),
          ],
          if (onPreview != null) ...[
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                key: const Key('open-pet-profile-draft-preview'),
                onPressed: onPreview,
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: const Text('看看小万如何整理档案'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
