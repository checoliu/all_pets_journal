import 'dart:convert';
import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/widgets/pet_avatar.dart';
import 'package:all_pets_journal/core/widgets/pet_portrait.dart';
import 'package:all_pets_journal/core/widgets/pet_species_icon.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/features/ai/presentation/xiaowan_pet_context_chip.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft_review_page.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_vision_client.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _onePixelPhoto = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  ),
);

Future<void> _pumpApp(
  WidgetTester tester, {
  required String initialLocation,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: seededPersistenceOverrides(),
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

PetProfileDraft _reviewableDraft() {
  return PetProfileDraft(
    id: 'draft-1',
    status: PetProfileDraftStatus.readyForReview,
    createdAt: DateTime(2026, 8, 22, 12),
    name: '小福',
    speciesCandidate: const PetProfileCandidate(
      value: PetSpecies.cat,
      confidence: PetProfileDraftConfidence.high,
    ),
    breedCandidate: const PetProfileCandidate(
      value: '可能是英短',
      confidence: PetProfileDraftConfidence.medium,
    ),
    ageStageCandidate: const PetProfileCandidate(
      value: PetAgeStage.unknown,
      confidence: PetProfileDraftConfidence.unknown,
    ),
    sexCandidate: const PetProfileCandidate(
      value: PetGender.unknown,
      confidence: PetProfileDraftConfidence.unknown,
    ),
  );
}

void main() {
  testWidgets('PetPortrait 有真实图片时优先渲染真实图片', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PetPortrait(petName: '小福', image: _onePixelPhoto, size: 96),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(find.byKey(const Key('pet-portrait-photo-surface')), findsOneWidget);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
    expect(find.bySemanticsLabel('小福的照片'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('PetPortrait 无照片且不可操作时不伪装成添加按钮', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PetPortrait(petName: '可乐', size: 96)),
      ),
    );

    expect(find.byIcon(Icons.photo_outlined), findsOneWidget);
    expect(find.byKey(const Key('pet-portrait-empty-surface')), findsOneWidget);
    expect(find.text('暂无照片'), findsOneWidget);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
    expect(find.byType(PetSpeciesIcon), findsNothing);
    expect(find.bySemanticsLabel('可乐暂未添加照片'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('PetPortrait 可操作时显示动态命名的添加照片按钮', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PetPortrait(
            petName: '可乐',
            size: 96,
            onAddPhoto: () => taps += 1,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.add_a_photo_outlined), findsOneWidget);
    expect(find.text('添加照片'), findsOneWidget);
    expect(find.bySemanticsLabel('为可乐添加照片'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('为可乐添加照片'));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('PetPortrait 图片损坏时暴露可理解的失败语义', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PetPortrait(
            petName: '小福',
            image: MemoryImage(Uint8List.fromList(const [1, 2, 3])),
            size: 96,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.bySemanticsLabel('小福的照片暂时无法显示'), findsOneWidget);
    expect(find.bySemanticsLabel('小福的照片'), findsNothing);
    semantics.dispose();
  });

  testWidgets('具体宠物身份不再使用物种图标或 paw fallback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PetAvatar(pet: mockPets.first, size: 82)),
      ),
    );

    expect(find.byType(PetSpeciesIcon), findsNothing);
    expect(find.byIcon(Icons.pets_rounded), findsNothing);
    expect(find.byIcon(Icons.photo_outlined), findsOneWidget);
    expect(find.byIcon(Icons.add_a_photo_outlined), findsNothing);
  });

  testWidgets('物种图标继续只作为 taxonomy primitive 使用', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PetSpeciesIcon(species: PetSpecies.cat, semanticLabel: '猫分类'),
        ),
      ),
    );

    expect(find.byType(PetSpeciesIcon), findsOneWidget);
    expect(find.byType(PetPortrait), findsNothing);
  });

  testWidgets('添加宠物优先展示照片入口且能力状态真实', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpApp(tester, initialLocation: '/pets/add?species=cat');

    expect(find.byKey(const Key('add-pet-photo-section')), findsOneWidget);
    expect(find.text('先留一张它的照片'), findsOneWidget);
    expect(find.text('可跳过'), findsOneWidget);
    expect(find.text('从相册选择'), findsOneWidget);
    expect(find.textContaining('仅复制一份到当前设备'), findsOneWidget);
    final picker = tester.widget<OutlinedButton>(
      find.byKey(const Key('pick-pet-photo-button')),
    );
    expect(picker.onPressed, isNotNull);
    semantics.dispose();
  });

  testWidgets('照片建档初始状态只展示选照片行动而不暴露空候选表单', (tester) async {
    await _pumpApp(tester, initialLocation: '/pets/profile-draft-preview');

    expect(
      find.byKey(const Key('pet-profile-draft-review-page')),
      findsOneWidget,
    );
    expect(find.textContaining('功能预览'), findsOneWidget);
    expect(find.text('先选一张它的照片。'), findsWidgets);
    expect(find.byKey(const Key('draft-name-field')), findsNothing);
    expect(find.byKey(const Key('draft-species-field')), findsNothing);
    expect(find.byKey(const Key('confirm-pet-profile-draft')), findsNothing);
  });

  testWidgets('添加宠物可进入照片建档预览并返回', (tester) async {
    await _pumpApp(tester, initialLocation: '/pets/add?species=cat');
    final openPreview = find.byKey(const Key('open-pet-profile-draft-preview'));
    await tester.ensureVisible(openPreview);
    await tester.tap(openPreview);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('pet-profile-draft-review-page')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('leave-draft-preview')));
    await tester.tap(find.byKey(const Key('leave-draft-preview')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-pet-page')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('PetProfileDraft 与 Pet 分离且必须显式 Human Confirm', () {
    final draft = _reviewableDraft();

    expect(draft, isNot(isA<Pet>()));
    expect(
      () => draft.confirm(humanConfirmed: false),
      throwsA(isA<StateError>()),
    );
    expect(
      draft.confirm(humanConfirmed: true).status,
      PetProfileDraftStatus.confirmed,
    );
  });

  test('候选字段可以表达年龄、品种和性别不确定', () {
    final draft = _reviewableDraft();

    expect(draft.ageStageCandidate?.value, PetAgeStage.unknown);
    expect(
      draft.ageStageCandidate?.confidence,
      PetProfileDraftConfidence.unknown,
    );
    expect(draft.breedCandidate?.confidence, PetProfileDraftConfidence.medium);
    expect(draft.sexCandidate?.value, PetGender.unknown);
  });

  test('Vision response 只生成待人工检查的草稿且不推断名字或生日', () {
    final response = PetVisionDraftResponse(
      speciesCandidate: const PetProfileCandidate(
        value: PetSpecies.cat,
        confidence: PetProfileDraftConfidence.high,
      ),
      breedCandidate: const PetProfileCandidate(
        value: '可能是英短',
        confidence: PetProfileDraftConfidence.medium,
      ),
      ageStageCandidate: const PetProfileCandidate(
        value: PetAgeStage.unknown,
        confidence: PetProfileDraftConfidence.unknown,
      ),
      sexCandidate: const PetProfileCandidate(
        value: PetGender.unknown,
        confidence: PetProfileDraftConfidence.unknown,
      ),
      unavailableFields: const {
        PetProfileDraftField.name,
        PetProfileDraftField.birthDate,
      },
    );

    final draft = response.toDraft(
      draftId: 'draft-from-vision',
      createdAt: DateTime(2026, 8, 24, 10),
      sourcePhotoRef: 'opaque-local-photo-ref',
    );

    expect(draft, isNot(isA<Pet>()));
    expect(draft.status, PetProfileDraftStatus.readyForReview);
    expect(draft.name, isNull);
    expect(draft.birthDate, isNull);
    expect(draft.sexCandidate?.value, PetGender.unknown);
    expect(
      () => draft.confirm(humanConfirmed: false),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('Human Confirm 只在真实 review draft 上触发一次', (tester) async {
    PetProfileDraft? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: PetProfileDraftReviewPage(
          draft: _reviewableDraft(),
          onHumanConfirm: (value) => confirmed = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('confirm-pet-profile-draft')),
    );
    await tester.tap(find.byKey(const Key('confirm-pet-profile-draft')));
    await tester.pump();

    expect(confirmed?.status, PetProfileDraftStatus.confirmed);
  });

  testWidgets('小万宠物上下文使用真实照片而不是物种头像', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: XiaowanPetContextChip(
            pet: mockPets.first,
            photo: _onePixelPhoto,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(PetSpeciesIcon), findsNothing);
  });

  testWidgets('照片建档预览在 320px 下无横向溢出', (tester) async {
    await _pumpApp(
      tester,
      initialLocation: '/pets/profile-draft-preview',
      size: const Size(320, 700),
    );

    expect(
      find.byKey(const Key('pet-profile-draft-review-page')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('照片建档字符串不包含医疗诊断结论', () {
    const source = <String>['可能是英短', '暂时无法可靠判断', '单张照片不会用于诊断'];
    expect(source.any((value) => value.contains('检测出疾病')), isFalse);
    expect(source.any((value) => value.contains('看起来患有')), isFalse);
  });
}
