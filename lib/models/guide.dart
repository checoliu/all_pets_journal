import 'pet.dart';

class GuideCategory {
  const GuideCategory({
    required this.id,
    required this.name,
    required this.species,
  });

  final String id;
  final String name;
  final PetSpecies species;
}

class GuideArticle {
  const GuideArticle({
    required this.id,
    required this.species,
    required this.categoryId,
    required this.title,
    required this.summary,
    required this.content,
    required this.updatedAt,
    required this.coverColorValue,
    this.tags = const [],
    this.source = '万宠日记内容组',
  });

  final String id;
  final PetSpecies species;
  final String categoryId;
  final String title;
  final String summary;
  final String content;
  final DateTime updatedAt;
  final int coverColorValue;
  final List<String> tags;
  final String source;
}
