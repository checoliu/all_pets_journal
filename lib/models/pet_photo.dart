class PetPhoto {
  const PetPhoto({
    required this.id,
    required this.petId,
    required this.createdAt,
    required this.colorValue,
    this.caption,
  });

  final String id;
  final String petId;
  final DateTime createdAt;
  final int colorValue;
  final String? caption;
}
