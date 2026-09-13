import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/theme/app_colors.dart';
import 'package:all_pets_journal/core/widgets/app_card.dart';
import 'package:all_pets_journal/core/widgets/app_scaled_icon.dart';
import 'package:all_pets_journal/core/widgets/pet_species_icon.dart';
import 'package:all_pets_journal/data/mock/mock_data.dart';
import 'package:all_pets_journal/data/mock/mock_providers.dart';
import 'package:all_pets_journal/features/pets/data/in_memory_pet_repository.dart';
import 'package:all_pets_journal/features/pets/data/pet_repository.dart';
import 'package:all_pets_journal/features/reminders/data/in_memory_reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/data/reminder_repository.dart';
import 'package:all_pets_journal/features/reminders/providers/reminder_providers.dart';
import 'package:all_pets_journal/models/pet.dart';
import 'package:all_pets_journal/models/pet_record.dart';
import 'package:all_pets_journal/models/pet_reminder.dart';
import 'package:all_pets_journal/models/user_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' show Tristate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

final _fixedNow = DateTime(2026, 8, 12, 10);

class _CapturingPetRepository extends InMemoryPetRepository {
  _CapturingPetRepository(super.seed);

  Pet? createdPet;

  @override
  Future<Pet> createPet({required String operationId, required Pet pet}) {
    createdPet = pet;
    return super.createPet(operationId: operationId, pet: pet);
  }
}

ProviderContainer _container({
  PetRepository? petRepository,
  ReminderRepository? reminderRepository,
  List<Override> overrides = const [],
}) {
  return ProviderContainer(
    overrides: [
      ...seededPersistenceOverrides(
        petRepository: petRepository,
        reminderRepository: reminderRepository,
      ),
      petEditClockProvider.overrideWithValue(() => _fixedNow),
      reminderClockProvider.overrideWithValue(() => _fixedNow),
      ...overrides,
    ],
  );
}

Future<void> _pump(
  WidgetTester tester,
  ProviderContainer container, {
  String initialLocation = '/home',
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: AllPetsJournalApp(initialLocation: initialLocation),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _completeCatPetForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('pet-name-field')), '日期测试');
  await tester.tap(find.byKey(const Key('pet-breed-field')));
  await tester.pumpAndSettle();
  final breed = find.byKey(const Key('breed-option-cat-british-shorthair'));
  await tester.ensureVisible(breed);
  await tester.tap(breed);
  await tester.pumpAndSettle();
}

Future<void> _savePet(WidgetTester tester) async {
  final save = find.byKey(const Key('save-pet-button'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('未选择到家日期时不会静默保存今天', (tester) async {
    final repository = _CapturingPetRepository(const []);
    final container = _container(petRepository: repository);
    await _pump(tester, container, initialLocation: '/pets/add?species=cat');
    await _completeCatPetForm(tester);

    expect(find.text('未填写'), findsOneWidget);
    await _savePet(tester);

    expect(repository.createdPet?.arrivalDate, isNull);
  });

  testWidgets('选择到家日期后保存真实日期', (tester) async {
    final repository = _CapturingPetRepository(const []);
    final container = _container(petRepository: repository);
    await _pump(tester, container, initialLocation: '/pets/add?species=cat');
    await _completeCatPetForm(tester);
    await tester.ensureVisible(find.byKey(const Key('pet-arrival-date-field')));
    await tester.tap(find.byKey(const Key('pet-arrival-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10'));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();

    await _savePet(tester);

    expect(repository.createdPet?.arrivalDate, DateTime(2026, 8, 10));
  });

  testWidgets('添加记录页显示本次使用边界说明', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');

    expect(find.byKey(const Key('record-demo-data-notice')), findsOneWidget);
    expect(find.textContaining('记录与所选照片保存在当前设备'), findsOneWidget);
    expect(find.textContaining('不会自动上传'), findsOneWidget);
  });

  testWidgets('添加记录提供真实照片草稿入口且不再显示占位状态', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = _container();
    await _pump(tester, container, initialLocation: '/records/add');

    final photoDraft = find.byKey(const Key('record-photo-draft'));
    await tester.ensureVisible(photoDraft);
    expect(photoDraft, findsOneWidget);
    expect(find.byKey(const Key('add-record-photo')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('添加照片')), findsAtLeastNWidgets(1));
    expect(find.text('暂不可用'), findsNothing);
    expect(find.byKey(const Key('save-record-button')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('提醒页显示本次使用边界且明确不发送系统通知', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/reminders');

    expect(find.byKey(const Key('reminder-demo-data-notice')), findsOneWidget);
    expect(find.textContaining('不会发送系统通知'), findsOneWidget);
  });

  testWidgets('提醒创建时间默认可见且可编辑', (tester) async {
    final repository = InMemoryReminderRepository();
    final container = _container(
      reminderRepository: repository,
      overrides: [
        reminderDatePickerProvider.overrideWithValue(
          (_, _) async => DateTime(2026, 8, 13),
        ),
        reminderTimePickerProvider.overrideWithValue(
          (_, _) async => const TimeOfDay(hour: 12, minute: 0),
        ),
      ],
    );
    await _pump(tester, container, initialLocation: '/reminders');
    await tester.tap(find.byKey(const Key('new-reminder-button')));
    await tester.pumpAndSettle();

    expect(find.text('2026年8月12日 11:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminder-due-at-field')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-reminder-title-field')),
      '时间可见提醒',
    );
    await tester.tap(find.byKey(const Key('save-new-reminder')));
    await tester.pumpAndSettle();

    expect(repository.getAll().single.dueAt, DateTime(2026, 8, 13, 12));
    expect(find.text('已加入当前提醒列表'), findsOneWidget);
    expect(find.textContaining('通知已设置'), findsNothing);
  });

  testWidgets('提醒空列表显示真实空状态和可用创建入口', (tester) async {
    final container = _container(
      reminderRepository: InMemoryReminderRepository(),
    );
    await _pump(tester, container, initialLocation: '/reminders');

    expect(find.byKey(const Key('reminder-empty-state')), findsOneWidget);
    expect(find.text('还没有提醒'), findsOneWidget);
    expect(find.byKey(const Key('new-reminder-button')), findsOneWidget);
  });

  testWidgets('首页最近记录为空时显示空状态且不再展示攻略入口', (tester) async {
    final container = _container(
      overrides: [
        currentPetRecordsProvider.overrideWithValue(const <PetRecord>[]),
      ],
    );
    await _pump(tester, container);

    expect(find.byKey(const Key('home-records-empty-state')), findsOneWidget);
    expect(find.byKey(const Key('home-guides-empty-state')), findsNothing);
    expect(find.text('示例攻略'), findsNothing);
  });

  testWidgets('小万页面准确显示服务准备状态且不伪造回复', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/ai');

    expect(find.byKey(const Key('ai-page')), findsOneWidget);
    expect(find.text('小万还在准备中'), findsOneWidget);
    expect(find.byKey(const Key('ai-message-assistant-demo')), findsNothing);
    expect(find.textContaining('已分析'), findsNothing);
  });

  testWidgets('设置隐藏轻柔动效且提醒不表现为可操作开关', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/profile');

    expect(find.text('暂未开放'), findsOneWidget);
    expect(find.text('轻柔动效'), findsNothing);
    expect(find.byKey(const Key('settings-motion-title')), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  test('隐藏轻柔动效设置不删除已有偏好兼容字段', () {
    expect(UserPreferences.defaults().gentleMotionEnabled, isTrue);
  });

  test('遗留本地 Guide 数据在后续清理前仍保持结构完整', () {
    expect(mockGuides, hasLength(12));
    for (final guide in mockGuides) {
      expect(guide.content.length, greaterThan(300), reason: guide.id);
      expect(
        RegExp(r'^## ', multiLine: true).allMatches(guide.content).length,
        greaterThanOrEqualTo(3),
        reason: guide.id,
      );
      expect(guide.content, contains('1. '), reason: guide.id);
      expect(guide.source, '本地示例内容');
      expect(guide.content, isNot(contains('审核人')));
      expect(guide.content, isNot(contains('内容组')));
    }
  });

  testWidgets('AI 建议只填写输入框且不会自动生成消息', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/ai');

    await tester.tap(find.byKey(const Key('ai-suggestion-0')));
    await tester.pump();

    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      '这几天能拍成什么故事？',
    );
    expect(find.byKey(const Key('ai-message-assistant-demo')), findsNothing);
  });

  testWidgets('大字体下底部导航图标适度放大且保持上限', (tester) async {
    final container = _container();
    await _pump(tester, container);

    final selectedIcon = find.descendant(
      of: find.byKey(const Key('nav-home-selected-icon')),
      matching: find.byType(Icon),
    );
    expect(tester.widget<Icon>(selectedIcon).size, 24);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(selectedIcon).size, closeTo(27.6, 0.01));
    final largeTextHeight = tester
        .widget<NavigationBar>(find.byType(NavigationBar))
        .height!;
    expect(largeTextHeight, greaterThan(72));
    expect(largeTextHeight, lessThanOrEqualTo(80));
    expect(tester.takeException(), isNull);
  });

  test('图标无障碍缩放在极大字体下仍不超过 1.22 倍', () {
    expect(AppIconScale.factorFor(TextScaler.noScaling), 1);
    expect(AppIconScale.factorFor(const TextScaler.linear(2)), 1.15);
    expect(
      AppIconScale.factorFor(const TextScaler.linear(4)),
      AppIconScale.maxFactor,
    );
  });

  testWidgets('隐私和关于信息行不再显示虚假导航箭头', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/profile');

    for (final key in [
      const Key('privacy-info-row'),
      const Key('about-info-row'),
    ]) {
      final tile = tester.widget<ListTile>(find.byKey(key));
      expect(tile.onTap, isNull);
      expect(tile.trailing, isNull);
    }
    expect(find.textContaining('多端界面预览'), findsNothing);
  });

  testWidgets('帮助反馈连续点击只保留一个本地结果提示', (tester) async {
    final container = _container();
    await _pump(tester, container, initialLocation: '/help-feedback');
    await tester.enterText(
      find.byKey(const Key('feedback-content-field')),
      '这是本地反馈检查',
    );
    final submit = find.byKey(const Key('submit-feedback-button'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.tap(submit, warnIfMissed: false);
    await tester.pump();

    expect(find.text('已检查本地反馈内容，未发送'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('帮助反馈字符计数提供中文剩余字数语义', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = _container();
    await _pump(tester, container, initialLocation: '/help-feedback');

    expect(find.bySemanticsLabel('还可以输入 120 个字'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('feedback-content-field')),
      '万宠日记',
    );
    await tester.pump();
    expect(find.bySemanticsLabel('还可以输入 116 个字'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AppCard 只为真实可点击卡片暴露 button 语义', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppCard(semanticLabel: '静态卡片', child: Text('静态内容')),
              AppCard(
                semanticLabel: '可点击卡片',
                onTap: _noop,
                child: Text('打开详情'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester
          .getSemantics(find.bySemanticsLabel(RegExp('可点击卡片')))
          .flagsCollection
          .isButton,
      isTrue,
    );
    expect(
      tester.getSemantics(find.text('静态内容')).flagsCollection.isButton,
      isFalse,
    );
    semantics.dispose();
  });

  testWidgets('日历日期语义包含完整日期、选中状态和事件数量', (tester) async {
    final semantics = tester.ensureSemantics();
    final container = _container(
      overrides: [
        currentPetRemindersProvider.overrideWithValue([
          PetReminder(
            id: 'calendar-reminder',
            petId: 'pet-cat',
            type: 'custom',
            title: '日历提醒',
            dueAt: DateTime.now().toLocal(),
            scheduleLabel: '单次',
          ),
        ]),
      ],
    );
    await _pump(tester, container, initialLocation: '/calendar');
    final now = DateTime.now().toLocal();
    final day = find.byKey(
      Key('calendar-day-${now.year}-${now.month}-${now.day}'),
    );
    final node = tester.getSemantics(day);

    expect(node.label, contains('${now.year}年${now.month}月${now.day}日'));
    expect(node.label, contains('已选择'));
    expect(node.label, contains('项记录'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.flagsCollection.isSelected, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('200% 字体下关键 D1b 页面无布局异常', (tester) async {
    final container = _container(
      reminderRepository: InMemoryReminderRepository(),
    );
    await _pump(
      tester,
      container,
      initialLocation: '/reminders',
      size: const Size(390, 844),
      textScale: 2,
    );

    expect(find.byKey(const Key('reminders-page')), findsOneWidget);
    expect(find.byKey(const Key('new-reminder-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final location in <String>[
    '/records/add',
    '/ai',
    '/calendar',
    '/profile',
    '/help-feedback',
    '/pets/add?species=cat',
  ]) {
    testWidgets('200% 字体下 $location 保持可用', (tester) async {
      final container = _container();
      await _pump(
        tester,
        container,
        initialLocation: location,
        size: const Size(390, 844),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });
  }

  test('D1b 深色语义色在对应浅背景达到普通文本对比度', () {
    expect(
      _contrast(AppColors.orangeText, AppColors.orangeSoft),
      greaterThan(4.5),
    );
    expect(
      _contrast(AppColors.greenText, AppColors.greenSoft),
      greaterThan(4.5),
    );
    expect(_contrast(AppColors.blueText, AppColors.blueSoft), greaterThan(4.5));
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('物种选择页在 ${width.toInt()}px 下使用无圆底的大图案卡片', (tester) async {
      final container = _container();
      await _pump(
        tester,
        container,
        initialLocation: '/pets/select',
        size: Size(width, 844),
      );

      final page = find.byKey(const Key('pet-species-page'));
      expect(
        find.descendant(of: page, matching: find.byType(CircleAvatar)),
        findsNothing,
      );
      for (final species in PetSpecies.values) {
        final card = find.byKey(Key('species-${species.code}'));
        final icon = find.descendant(
          of: card,
          matching: find.byType(PetSpeciesIcon),
        );
        final label = find.descendant(
          of: card,
          matching: find.text(species.label),
        );

        expect(icon, findsOneWidget);
        expect(tester.getSize(icon), const Size.square(64));
        expect(tester.getRect(card).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(card).right, lessThanOrEqualTo(width));
        expect(tester.widget<Text>(label).style?.fontWeight, FontWeight.w500);
        expect(tester.widget<Text>(label).style?.color, AppColors.inkMuted);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('物种图标使用可替换素材路径且不再由 CustomPainter 绘制', (tester) async {
    const expectedPaths = {
      PetSpecies.cat: 'assets/images/species/species_cat.png',
      PetSpecies.dog: 'assets/images/species/species_dog.png',
      PetSpecies.bird: 'assets/images/species/species_bird.png',
      PetSpecies.aquatic: 'assets/images/species/species_aquatic.png',
      PetSpecies.reptile: 'assets/images/species/species_reptile.png',
      PetSpecies.turtle: 'assets/images/species/species_turtle.png',
      PetSpecies.rodent: 'assets/images/species/species_rodent.png',
      PetSpecies.other: 'assets/images/species/species_other.png',
    };
    await tester.pumpWidget(
      MaterialApp(
        home: Wrap(
          children: [
            for (final species in PetSpecies.values)
              PetSpeciesIcon(
                species: species,
                semanticLabel: '${species.label}图标',
              ),
          ],
        ),
      ),
    );

    expect(
      find.byType(PetSpeciesIcon),
      findsNWidgets(PetSpecies.values.length),
    );
    expect(find.byType(Image), findsNWidgets(PetSpecies.values.length));
    expect(
      find.descendant(
        of: find.byType(PetSpeciesIcon),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
    for (final entry in expectedPaths.entries) {
      expect(find.bySemanticsLabel('${entry.key.label}图标'), findsOneWidget);
      expect(PetSpeciesArtworkCatalog.assetPathFor(entry.key), entry.value);
    }
  });

  testWidgets('物种素材缺失时显示中性分类 fallback 且不崩溃', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _MissingSpeciesAssetBundle(),
        child: const MaterialApp(
          home: PetSpeciesIcon(
            species: PetSpecies.reptile,
            semanticLabel: '爬宠图标',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('pet-species-fallback-reptile')),
      findsOneWidget,
    );
    expect(find.text('爬'), findsOneWidget);
    expect(find.bySemanticsLabel('爬宠图标'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _MissingSpeciesAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    throw FlutterError('Missing test asset: $key');
  }
}

void _noop() {}

double _contrast(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground.computeLuminance()
      : background.computeLuminance();
  final darker = foreground.computeLuminance() > background.computeLuminance()
      ? background.computeLuminance()
      : foreground.computeLuminance();
  return (lighter + 0.05) / (darker + 0.05);
}
