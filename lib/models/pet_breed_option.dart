import 'pet.dart';

enum PetLegalStatus {
  ordinaryCompanion,
  localCheckRequired,
  permitOrProvenanceRequired,
  unsupported,
  unverified,
}

extension PetLegalStatusLabels on PetLegalStatus {
  String get label => switch (this) {
    PetLegalStatus.ordinaryCompanion => '常规伴侣动物',
    PetLegalStatus.localCheckRequired => '需核验当地规定',
    PetLegalStatus.permitOrProvenanceRequired => '需合法来源或许可',
    PetLegalStatus.unsupported => '当前不提供普通建档',
    PetLegalStatus.unverified => '合法状态待核验',
  };
}

class PetBreedSelection {
  const PetBreedSelection({required this.name, required this.isCustom});

  final String name;
  final bool isCustom;
}

class PetBreedOption {
  const PetBreedOption({
    required this.id,
    required this.species,
    required this.displayName,
    required this.standardChineseName,
    required this.scientificName,
    required this.pinyin,
    required this.initials,
    required this.englishName,
    required this.aliases,
    required this.firstLetter,
    required this.isCommon,
    required this.legalStatus,
    required this.applicableRegion,
    required this.requiresPermit,
    required this.requiresLegalProvenance,
    required this.legalBasis,
    required this.legalSourceUrl,
    required this.legalNotes,
    required this.lastLegalReviewAt,
    required this.isFirstVersionWhitelisted,
  });

  final String id;
  final PetSpecies species;
  final String displayName;
  final String standardChineseName;
  final String? scientificName;
  final String pinyin;
  final String initials;
  final String englishName;
  final List<String> aliases;
  final String firstLetter;
  final bool isCommon;
  final PetLegalStatus legalStatus;
  final String applicableRegion;
  final bool? requiresPermit;
  final bool? requiresLegalProvenance;
  final String legalBasis;
  final String legalSourceUrl;
  final String legalNotes;
  final DateTime lastLegalReviewAt;
  final bool isFirstVersionWhitelisted;

  bool get isSelectableInDefaultList {
    return isFirstVersionWhitelisted &&
        (legalStatus == PetLegalStatus.ordinaryCompanion ||
            legalStatus == PetLegalStatus.localCheckRequired);
  }

  Iterable<String> get searchableTerms sync* {
    yield displayName;
    yield standardChineseName;
    if (scientificName case final value?) {
      yield value;
    }
    yield* pinyin.split(RegExp(r'\s+'));
    yield* initials.split(RegExp(r'\s+'));
    yield englishName;
    yield* aliases;
  }

  bool matches(String query) {
    final normalizedQuery = normalizeBreedSearch(query);
    if (normalizedQuery.isEmpty) {
      return true;
    }
    return searchableTerms.any(
      (term) => normalizeBreedSearch(term).contains(normalizedQuery),
    );
  }

  bool exactlyMatches(String query) {
    final normalizedQuery = normalizeBreedSearch(query);
    if (normalizedQuery.isEmpty) {
      return false;
    }
    return searchableTerms.any(
      (term) => normalizeBreedSearch(term) == normalizedQuery,
    );
  }
}

extension PetSpeciesBreedLabels on PetSpecies {
  String get breedFieldLabel => switch (this) {
    PetSpecies.cat => '猫咪品种',
    PetSpecies.dog => '犬种',
    PetSpecies.bird => '鸟类种类',
    PetSpecies.aquatic => '水族种类或品系',
    PetSpecies.reptile => '爬宠种类或形态',
    PetSpecies.turtle => '乌龟种类',
    PetSpecies.rodent => '鼠类种类或品种',
    PetSpecies.other => '具体种类',
  };

  String get breedSelectionTitle => switch (this) {
    PetSpecies.cat => '选择猫咪品种',
    PetSpecies.dog => '选择犬种',
    PetSpecies.bird => '选择鸟类种类',
    PetSpecies.aquatic => '选择水族种类',
    PetSpecies.reptile => '选择爬宠种类',
    PetSpecies.turtle => '选择乌龟种类',
    PetSpecies.rodent => '选择鼠类种类',
    PetSpecies.other => '选择具体种类',
  };
}

String normalizeBreedSearch(String value) {
  return value.trim().toLowerCase().replaceAll(
    RegExp(r'[^a-z0-9\u4e00-\u9fff]+'),
    '',
  );
}

String? validateCustomBreedName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) {
    return '请输入自定义品种或种类';
  }
  if (name.length > 40) {
    return '自定义品种最多 40 个字符';
  }

  final normalized = name.toLowerCase();
  const sensitiveWords = [
    '密码',
    '账号',
    '账户',
    '手机号',
    '电话号码',
    '联系电话',
    '邮箱',
    '微信',
    'qq号',
    'password',
    'account',
    'email',
  ];
  final containsSensitiveWord = sensitiveWords.any(normalized.contains);
  final containsEmail = RegExp(
    r'[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}',
    caseSensitive: false,
  ).hasMatch(name);
  final containsPhoneLikeNumber = RegExp(r'(?:\d[\s-]*){7,}').hasMatch(name);
  if (containsSensitiveWord || containsEmail || containsPhoneLikeNumber) {
    return '品种字段不能填写联系方式、密码或账号信息';
  }
  return null;
}
