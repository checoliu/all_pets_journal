import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_scaled_icon.dart';
import '../../../models/pet_record_media.dart';
import '../providers/record_providers.dart';

class RecordMediaStrip extends ConsumerWidget {
  const RecordMediaStrip({required this.recordId, super.key});

  final String recordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final media = ref.watch(recordMediaForRecordProvider(recordId));
    return media.when(
      data: (items) {
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: SizedBox(
            key: Key('record-media-strip-$recordId'),
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) =>
                  _RecordMediaThumbnail(item: items[index], index: index),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _RecordMediaThumbnail extends ConsumerWidget {
  const _RecordMediaThumbnail({required this.item, required this.index});

  final PetRecordMedia item;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(recordMediaBytesProvider(item.asset.id));
    return Semantics(
      image: true,
      label: '查看记录照片 ${index + 1}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          key: Key('record-media-${item.asset.id}'),
          width: 86,
          height: 86,
          child: bytes.when(
            data: (value) => value == null
                ? const _MissingRecordMedia()
                : Image.memory(
                    value,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _MissingRecordMedia(),
                  ),
            loading: () => const ColoredBox(
              color: AppColors.cream,
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (_, _) => const _MissingRecordMedia(),
          ),
        ),
      ),
    );
  }
}

class _MissingRecordMedia extends StatelessWidget {
  const _MissingRecordMedia();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.blueSoft,
      child: Center(
        child: AppScaledIcon(
          Icons.image_not_supported_outlined,
          color: AppColors.inkMuted,
        ),
      ),
    );
  }
}
