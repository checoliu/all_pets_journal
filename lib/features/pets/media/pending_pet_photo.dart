import 'dart:typed_data';

class PendingPetPhoto {
  const PendingPetPhoto({
    required this.bytes,
    required this.originalFileName,
    required this.width,
    required this.height,
    this.mimeType,
  });

  final Uint8List bytes;
  final String originalFileName;
  final String? mimeType;
  final int width;
  final int height;

  String get preferredExtension {
    final normalizedMime = mimeType?.toLowerCase();
    if (normalizedMime == 'image/png') return 'png';
    if (normalizedMime == 'image/webp') return 'webp';
    if (normalizedMime == 'image/heic' || normalizedMime == 'image/heif') {
      return 'heic';
    }
    if (normalizedMime == 'image/jpeg' || normalizedMime == 'image/jpg') {
      return 'jpg';
    }
    final name = originalFileName.toLowerCase();
    for (final extension in ['png', 'webp', 'heic', 'heif', 'jpeg', 'jpg']) {
      if (name.endsWith('.$extension')) {
        return extension == 'jpeg' ? 'jpg' : extension;
      }
    }
    return 'jpg';
  }
}
