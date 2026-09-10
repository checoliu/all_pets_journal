import 'dart:typed_data';

enum XiaowanAttachmentMediaType { image }

enum XiaowanAttachmentSource { photoLibrary }

const maxXiaowanImageAttachments = 9;

class XiaowanAttachmentDraft {
  const XiaowanAttachmentDraft({
    required this.bytes,
    required this.originalFileName,
    required this.mediaType,
    required this.width,
    required this.height,
    required this.fileSizeBytes,
    required this.source,
    this.mimeType,
  });

  final Uint8List bytes;
  final String originalFileName;
  final XiaowanAttachmentMediaType mediaType;
  final String? mimeType;
  final int width;
  final int height;
  final int fileSizeBytes;
  final XiaowanAttachmentSource source;
}
