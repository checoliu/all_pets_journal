import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/records/data/in_memory_record_repository.dart';
import 'package:all_pets_journal/features/records/providers/record_providers.dart';
import 'package:all_pets_journal/features/records/services/weight_unit_resolver.dart';
import 'package:all_pets_journal/features/settings/data/in_memory_user_preference_repository.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/user_preferences.dart';
import 'package:all_pets_journal/models/weight_unit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
  String initialLocation = '/profile',
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

Pet _pet(PetSpecies species) =>
    mockPets.firstWhere((pet) => pet.species == species);

void main() {
  testWidgets('不再显示单独的自动文案并显示按宠物自动', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(tester, container);

    expect(find.text('自动'), findsNothing);
    expect(find.text('按宠物自动'), findsOneWidget);
    expect(find.text('猫狗通常使用 kg，鸟类和鼠类通常使用 g；记录时仍可单独修改。'), findsOneWidget);
  });

  testWidgets('默认重量单位标题和选项与设置文字左对齐', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(tester, container);

    final switchTitleX = tester
        .getTopLeft(find.byKey(const Key('settings-reminder-title')))
        .dx;
    final weightTitleX = tester
        .getTopLeft(find.byKey(const Key('settings-weight-unit-title')))
        .dx;
    final optionsX = tester
        .getTopLeft(find.byKey(const Key('weight-unit-options')))
        .dx;
    final helperX = tester
        .getTopLeft(find.byKey(const Key('settings-weight-unit-helper')))
        .dx;
    final reminderIconX = tester
        .getCenter(find.byKey(const Key('settings-reminder-icon')))
        .dx;
    final weightIconX = tester
        .getCenter(find.byKey(const Key('settings-weight-unit-icon')))
        .dx;

    expect((switchTitleX - weightTitleX).abs(), lessThanOrEqualTo(1));
    expect((weightTitleX - optionsX).abs(), lessThanOrEqualTo(1));
    expect((weightTitleX - helperX).abs(), lessThanOrEqualTo(1));
    expect((reminderIconX - weightIconX).abs(), lessThanOrEqualTo(1));
  });

  test('猫和狗在按宠物自动时使用 kg', () {
    for (final species in [PetSpecies.cat, PetSpecies.dog]) {
      expect(
        resolveDefaultWeightUnit(
          preference: WeightUnitPreference.byPet,
          pet: _pet(species),
          records: const [],
        ),
        WeightUnit.kg,
      );
    }
  });

  test('鸟类和鼠类在按宠物自动时使用 g', () {
    for (final species in [PetSpecies.bird, PetSpecies.rodent]) {
      expect(
        resolveDefaultWeightUnit(
          preference: WeightUnitPreference.byPet,
          pet: _pet(species),
          records: const [],
        ),
        WeightUnit.g,
      );
    }
  });

  test('水族爬宠和其他在无历史单位时要求选择', () {
    final other = _pet(
      PetSpecies.cat,
    ).copyWith(id: 'pet-other', species: PetSpecies.other);
    for (final pet in [
      _pet(PetSpecies.aquatic),
      _pet(PetSpecies.reptile),
      other,
    ]) {
      expect(
        resolveDefaultWeightUnit(
          preference: WeightUnitPreference.byPet,
          pet: pet,
          records: const [],
        ),
        isNull,
      );
    }
  });

  test('水族爬宠和其他优先使用最近一次重量单位', () {
    final reptile = _pet(PetSpecies.reptile);
    final records = [
      PetRecord(
        id: 'old',
        petId: reptile.id,
        type: PetRecordType.weight,
        title: '旧记录',
        valueLabel: '0.06 kg',
        occurredAt: DateTime(2026, 7, 1),
      ),
      PetRecord(
        id: 'latest',
        petId: reptile.id,
        type: PetRecordType.weight,
        title: '最近记录',
        valueLabel: '61 g',
        occurredAt: DateTime(2026, 7, 20),
      ),
    ];

    expect(
      resolveDefaultWeightUnit(
        preference: WeightUnitPreference.byPet,
        pet: reptile,
        records: records,
      ),
      WeightUnit.g,
    );
  });

  testWidgets('用户手动选择 kg 或 g 后保存到全局偏好状态', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(tester, container);
    final kg = find.byKey(const Key('weight-unit-kg'));
    final g = find.byKey(const Key('weight-unit-g'));

    await tester.ensureVisible(kg);
    await tester.tap(kg);
    await tester.pumpAndSettle();
    expect(
      container.read(weightUnitPreferenceProvider),
      WeightUnitPreference.kg,
    );

    await tester.tap(g);
    await tester.pumpAndSettle();
    expect(
      container.read(weightUnitPreferenceProvider),
      WeightUnitPreference.g,
    );
  });

  test('按宠物自动kg和g偏好会持久记录且不改写历史体重记录', () async {
    final recordRepository = InMemoryRecordRepository();
    final preferenceRepository = InMemoryUserPreferenceRepository(
      initial: UserPreferences.defaults().copyWith(currentPetId: 'pet-cat'),
    );
    final container = ProviderContainer(
      overrides: seededPersistenceOverrides(
        preferenceRepository: preferenceRepository,
        recordRepository: recordRepository,
      ),
    );
    addTearDown(container.dispose);

    final created = await container
        .read(recordListProvider.notifier)
        .create(
          operationId: 'historical-weight',
          petId: 'pet-cat',
          type: PetRecordType.weight,
          title: '历史体重',
          content: '保持原始单位',
          occurredAt: DateTime(2026, 7, 1),
          weightValue: 4.8,
          weightUnit: WeightUnit.kg,
        );
    expect(created, isNotNull);

    for (final preference in [
      WeightUnitPreference.byPet,
      WeightUnitPreference.kg,
      WeightUnitPreference.g,
    ]) {
      await container
          .read(userPreferenceControllerProvider.notifier)
          .selectWeightUnit(preference);
      expect(
        (await preferenceRepository.getPreferences()).weightUnitPreference,
        preference,
      );
    }

    final record = container.read(recordListProvider).single;
    expect(record.weightValue, 4.8);
    expect(record.weightUnit, WeightUnit.kg);
    expect(record.valueLabel, '4.8 kg');
  });

  testWidgets('App内提醒设置是不可操作的信息行', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(tester, container);

    expect(find.text('App 内提醒'), findsOneWidget);
    expect(find.text('暂未开放'), findsOneWidget);
    expect(find.text('系统通知尚未开放，当前仅展示提醒列表'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);
  });

  test('切换全局单位不会修改已有记录的原始值和单位', () async {
    final originalValues = [
      for (final record in mockRecords) (record.id, record.valueLabel),
    ];
    final container = createSeededPersistenceContainer();
    addTearDown(container.dispose);

    await container
        .read(userPreferenceControllerProvider.notifier)
        .selectWeightUnit(WeightUnitPreference.kg);
    await container
        .read(userPreferenceControllerProvider.notifier)
        .selectWeightUnit(WeightUnitPreference.g);

    expect([
      for (final record in mockRecords) (record.id, record.valueLabel),
    ], originalValues);
  });

  testWidgets('320px 下自动选项独占首行且无横向溢出', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(tester, container, size: const Size(320, 700));

    expect(find.text('按宠物自动（推荐）'), findsOneWidget);
    final autoTop = tester
        .getTopLeft(find.byKey(const Key('weight-unit-auto')))
        .dy;
    final kgTop = tester.getTopLeft(find.byKey(const Key('weight-unit-kg'))).dy;
    final gTop = tester.getTopLeft(find.byKey(const Key('weight-unit-g'))).dy;
    final reminderTitleX = tester
        .getTopLeft(find.byKey(const Key('settings-reminder-title')))
        .dx;
    final weightTitleX = tester
        .getTopLeft(find.byKey(const Key('settings-weight-unit-title')))
        .dx;
    final optionsX = tester
        .getTopLeft(find.byKey(const Key('weight-unit-options')))
        .dx;
    final helperX = tester
        .getTopLeft(find.byKey(const Key('settings-weight-unit-helper')))
        .dx;
    expect(autoTop, lessThan(kgTop));
    expect((kgTop - gTop).abs(), lessThan(1));
    expect((reminderTitleX - weightTitleX).abs(), lessThanOrEqualTo(1));
    expect((weightTitleX - optionsX).abs(), lessThanOrEqualTo(1));
    expect((weightTitleX - helperX).abs(), lessThanOrEqualTo(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('水族首次体重记录未选单位时阻止保存', (tester) async {
    final container = createSeededPersistenceContainer();
    await container
        .read(petMutationProvider.notifier)
        .selectPet(_pet(PetSpecies.aquatic).id);
    await _pump(
      tester,
      container,
      initialLocation: '/records/add?type=${Uri.encodeComponent('体重')}',
    );

    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('record-weight-unit-kg')))
          .selected,
      isFalse,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('record-weight-unit-g')))
          .selected,
      isFalse,
    );
    await tester.enterText(find.byKey(const Key('weight-value-field')), '320');
    await tester.enterText(find.byKey(const Key('record-title-field')), '称重');
    final save = find.byKey(const Key('save-record-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('weight-unit-required')), findsOneWidget);
    expect(container.read(recordListProvider), isEmpty);
  });

  testWidgets('记录页允许临时切换单位并保存结构化单位', (tester) async {
    final container = createSeededPersistenceContainer();
    await _pump(
      tester,
      container,
      initialLocation: '/records/add?type=${Uri.encodeComponent('体重')}',
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('record-weight-unit-kg')))
          .selected,
      isTrue,
    );

    await tester.tap(find.byKey(const Key('record-weight-unit-g')));
    await tester.enterText(find.byKey(const Key('weight-value-field')), '4800');
    await tester.enterText(
      find.byKey(const Key('record-title-field')),
      '临时使用克记录',
    );
    final save = find.byKey(const Key('save-record-button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final record = container.read(recordListProvider).single;
    expect(record.weightValue, 4800);
    expect(record.weightUnit, WeightUnit.g);
    expect(record.valueLabel, '4800 g');
  });

  testWidgets('全局 kg 或 g 覆盖无历史物种的自动默认', (tester) async {
    final container = createSeededPersistenceContainer();
    await container
        .read(userPreferenceControllerProvider.notifier)
        .selectWeightUnit(WeightUnitPreference.kg);
    await container
        .read(petMutationProvider.notifier)
        .selectPet(_pet(PetSpecies.reptile).id);
    await _pump(
      tester,
      container,
      initialLocation: '/records/add?type=${Uri.encodeComponent('体重')}',
    );

    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('record-weight-unit-kg')))
          .selected,
      isTrue,
    );
    expect(container.read(recordListProvider), isEmpty);
  });
}
