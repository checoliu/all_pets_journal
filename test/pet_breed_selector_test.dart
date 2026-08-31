import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/data/mock/pet_breed_options.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_breed_option.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

Future<void> _pumpAddPet(
  WidgetTester tester, {
  String speciesCode = 'cat',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: seededPersistenceOverrides(),
      child: AllPetsJournalApp(
        initialLocation: '/pets/add?species=$speciesCode',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openBreedSelector(
  WidgetTester tester, {
  String speciesCode = 'cat',
  Size size = const Size(390, 844),
}) async {
  await _pumpAddPet(tester, speciesCode: speciesCode, size: size);
  final breedField = find.byKey(const Key('pet-breed-field'));
  await tester.ensureVisible(breedField);
  await tester.tap(breedField);
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('pet-breed-selector-page')), findsOneWidget);
}

Future<void> _searchFor(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const Key('breed-search-field')), query);
  await tester.pumpAndSettle();
}

TextEditingController _breedController(WidgetTester tester) {
  final field = tester.widget<TextFormField>(
    find.byKey(const Key('pet-breed-field')),
  );
  return field.controller!;
}

Iterable<PetBreedOption> _regularOptionsFor(PetSpecies species) {
  return petBreedOptionsFor(
    species,
  ).where((option) => option.firstLetter != '#');
}

PetBreedOption _optionById(String id) {
  return petBreedOptions.singleWhere((option) => option.id == id);
}

void main() {
  test('默认列表只包含同物种且通过第一版白名单的选项', () {
    for (final species in PetSpecies.values) {
      final regularOptions = _regularOptionsFor(species);
      expect(
        petBreedOptionsFor(
          species,
        ).every((option) => option.species == species),
        isTrue,
      );
      expect(
        regularOptions.every((option) => option.isSelectableInDefaultList),
        isTrue,
      );
      expect(
        regularOptions.every(
          (option) =>
              option.legalStatus == PetLegalStatus.ordinaryCompanion ||
              option.legalStatus == PetLegalStatus.localCheckRequired,
        ),
        isTrue,
      );
    }

    expect(_regularOptionsFor(PetSpecies.bird), isEmpty);
    expect(_regularOptionsFor(PetSpecies.reptile), isEmpty);
    expect(_regularOptionsFor(PetSpecies.aquatic).length, 3);
    expect(_regularOptionsFor(PetSpecies.rodent).length, 2);
    expect(_regularOptionsFor(PetSpecies.other).length, 1);
  });

  test('常用名、标准名和英文名分别保存且可共同搜索', () {
    final britishShorthair = _optionById('cat-british-shorthair');
    expect(britishShorthair.displayName, '英短');
    expect(britishShorthair.standardChineseName, '英国短毛猫');
    expect(britishShorthair.englishName, 'British Shorthair');
    expect(britishShorthair.matches('英短'), isTrue);
    expect(britishShorthair.matches('英国短毛猫'), isTrue);
    expect(britishShorthair.matches('yingduan'), isTrue);
    expect(britishShorthair.matches('yd'), isTrue);
    expect(britishShorthair.matches('British Shorthair'), isTrue);

    expect(_optionById('small-pet-syrian-hamster').displayName, '金丝熊');
    expect(
      _optionById('small-pet-syrian-hamster').standardChineseName,
      '叙利亚仓鼠',
    );
    expect(_optionById('small-pet-guinea-pig').displayName, '荷兰猪');
    expect(_optionById('small-pet-guinea-pig').standardChineseName, '豚鼠');
    expect(_optionById('small-pet-chinchilla').displayName, '龙猫');
    expect(_optionById('small-pet-chinchilla').standardChineseName, '毛丝鼠');
  });

  test('待审核代表项保留内部状态但不进入普通选择列表', () {
    final reviewOnlyIds = {
      'cat-bengal',
      'small-pet-chinchilla',
      'bird-budgerigar',
      'bird-cockatiel',
      'reptile-leopard-gecko',
      'reptile-corn-snake',
    };

    for (final id in reviewOnlyIds) {
      final option = _optionById(id);
      expect(option.legalStatus, PetLegalStatus.unverified);
      expect(option.isFirstVersionWhitelisted, isFalse);
      expect(option.requiresPermit, isNull);
      expect(option.requiresLegalProvenance, isNull);
      expect(option.legalSourceUrl, startsWith('https://'));
      expect(
        petBreedOptionsFor(
          option.species,
        ).any((visible) => visible.id == option.id),
        isFalse,
      );
    }
  });

  test('自定义品种校验拒绝空白、过长和敏感信息', () {
    expect(validateCustomBreedName('   '), isNotNull);
    expect(validateCustomBreedName(List.filled(41, 'a').join()), isNotNull);
    expect(validateCustomBreedName('手机号 13800138000'), isNotNull);
    expect(validateCustomBreedName('高原卷耳测试种'), isNull);
  });

  test('不同物种使用对应字段和选择页标题', () {
    expect(PetSpecies.cat.breedFieldLabel, '猫咪品种');
    expect(PetSpecies.cat.breedSelectionTitle, '选择猫咪品种');
    expect(PetSpecies.dog.breedFieldLabel, '犬种');
    expect(PetSpecies.dog.breedSelectionTitle, '选择犬种');
    expect(PetSpecies.bird.breedFieldLabel, '鸟类种类');
    expect(PetSpecies.aquatic.breedFieldLabel, '水族种类或品系');
    expect(PetSpecies.reptile.breedFieldLabel, '爬宠种类或形态');
    expect(PetSpecies.turtle.breedFieldLabel, '乌龟种类');
    expect(PetSpecies.rodent.breedFieldLabel, '鼠类种类或品种');
    expect(PetSpecies.other.breedFieldLabel, '具体种类');
  });

  testWidgets('点击品种字段打开独立选择页面', (tester) async {
    await _pumpAddPet(tester);

    expect(find.text('猫咪品种 *'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pet-breed-field')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('pet-breed-selector-page')), findsOneWidget);
    expect(find.text('选择猫咪品种'), findsOneWidget);
    expect(find.byKey(const Key('breed-search-field')), findsOneWidget);
  });

  testWidgets('没有审核白名单的物种只显示提示和自定义分组', (tester) async {
    await _openBreedSelector(tester, speciesCode: 'bird');

    expect(find.byKey(const Key('breed-legal-notice')), findsOneWidget);
    expect(find.textContaining('当前不提供普通建档'), findsOneWidget);
    expect(find.text('虎皮鹦鹉'), findsNothing);
    expect(find.text('玄凤鹦鹉'), findsNothing);
    expect(find.text('英短'), findsNothing);
    expect(find.text('拉布拉多'), findsNothing);
    expect(
      find.byKey(const Key('breed-option-bird-special-custom')),
      findsOneWidget,
    );
  });

  testWidgets('中文标准名称搜索正常并显示常用名', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, '英国短毛猫');

    expect(
      find.byKey(const Key('breed-option-cat-british-shorthair')),
      findsOneWidget,
    );
    expect(find.text('英短'), findsOneWidget);
  });

  testWidgets('常用简称搜索正常', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, '英短');

    expect(
      find.byKey(const Key('breed-option-cat-british-shorthair')),
      findsOneWidget,
    );
  });

  testWidgets('完整拼音搜索正常', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, 'yingguoduanmaomao');

    expect(find.text('英短'), findsOneWidget);
  });

  testWidgets('常用简称拼音搜索正常', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, 'yingduan');

    expect(find.text('英短'), findsOneWidget);
  });

  testWidgets('拼音首字母搜索正常', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, 'yd');

    expect(find.text('英短'), findsOneWidget);
  });

  testWidgets('英文名称搜索正常', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, 'British Shorthair');

    expect(find.text('英短'), findsOneWidget);
  });

  testWidgets('点击字母索引更新当前分组并执行跳转', (tester) async {
    await _openBreedSelector(tester);

    expect(find.byKey(const Key('breed-index-M')), findsOneWidget);
    await tester.tap(find.byKey(const Key('breed-index-M')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('breed-index-active-M')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('# 分组包含不确定、混种、其他和自定义', (tester) async {
    await _openBreedSelector(tester);

    expect(
      find.byKey(const Key('breed-option-cat-special-unknown')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('breed-option-cat-special-mixed')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('breed-option-cat-special-other')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('breed-option-cat-special-custom')),
      findsOneWidget,
    );
  });

  testWidgets('待审核代表项搜索时不允许按普通自定义项放行', (tester) async {
    await _openBreedSelector(tester, speciesCode: 'bird');
    await _searchFor(tester, '玄凤');

    expect(find.byKey(const Key('breed-unsupported-prompt')), findsOneWidget);
    expect(find.textContaining('当前不提供普通建档'), findsOneWidget);
    expect(find.byKey(const Key('custom-breed-prompt')), findsNothing);
    expect(find.text('玄凤鹦鹉'), findsNothing);
  });

  testWidgets('犬种页面明确提示所在地规定可能不同', (tester) async {
    await _openBreedSelector(tester, speciesCode: 'dog');

    expect(find.textContaining('所在地现行规定'), findsOneWidget);
    expect(find.textContaining('全国合法'), findsNothing);
    expect(find.textContaining('合法可养'), findsNothing);
  });

  testWidgets('无匹配结果时可以使用输入创建自定义品种', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, '高原卷耳测试种');

    expect(find.text('未找到‘高原卷耳测试种’，使用此文字作为自定义品种'), findsOneWidget);
    expect(find.text('请确认动物来源合法，并遵守所在地野生动物、养犬、检疫和外来物种管理规定。'), findsOneWidget);
    await tester.tap(find.byKey(const Key('use-custom-breed-query')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    expect(_breedController(tester).text, '高原卷耳测试种');
    expect(find.byKey(const Key('custom-breed-legal-notice')), findsOneWidget);
  });

  testWidgets('选择本地品种后按常用名回填添加宠物表单', (tester) async {
    await _openBreedSelector(tester);
    await _searchFor(tester, '英短');

    await tester.tap(
      find.byKey(const Key('breed-option-cat-british-shorthair')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    expect(_breedController(tester).text, '英短');
    expect(find.byKey(const Key('custom-breed-legal-notice')), findsNothing);
  });

  testWidgets('取消选择后返回表单且不回填内容', (tester) async {
    await _openBreedSelector(tester);

    await tester.tap(find.byKey(const Key('cancel-breed-selection')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    expect(_breedController(tester).text, isEmpty);
  });

  testWidgets('320px 窄屏下搜索、索引和列表无横向溢出', (tester) async {
    await _openBreedSelector(tester, size: const Size(320, 700));

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('breed-letter-index')), findsOneWidget);
    await _searchFor(tester, 'yingduan');
    expect(find.text('英短'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
