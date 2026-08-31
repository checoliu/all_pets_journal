enum MediaType { image }

extension MediaTypeX on MediaType {
  String get persistedCode => name;
}

class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.mediaType,
    required this.localStorageKey,
    required this.createdAt,
    this.mimeType,
    this.width,
    this.height,
  });

  final String id;
  final MediaType mediaType;
  final String localStorageKey;
  final String? mimeType;
  final int? width;
  final int? height;
  final DateTime createdAt;
}
