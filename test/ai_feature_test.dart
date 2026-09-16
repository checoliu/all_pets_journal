import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/core/persistence/app_database.dart';
import 'package:all_pets_journal/core/persistence/persistence_providers.dart';
import 'package:all_pets_journal/core/theme/app_colors.dart';
import 'package:all_pets_journal/features/ai/domain/ai_chat_models.dart';
import 'package:all_pets_journal/features/ai/controllers/xiaowan_attachment_controller.dart';
import 'package:all_pets_journal/features/ai/presentation/ai_composer.dart';
import 'package:all_pets_journal/features/ai/presentation/ai_message_bubble.dart';
import 'package:all_pets_journal/features/ai/presentation/ai_sparkles_icon.dart';
import 'package:all_pets_journal/features/ai/presentation/xiaowan_mark.dart';
import 'package:all_pets_journal/features/ai/providers/ai_providers.dart';
import 'package:all_pets_journal/features/ai/services/ai_creative_service.dart';
import 'package:all_pets_journal/features/ai/services/unavailable_ai_creative_service.dart';
import 'package:all_pets_journal/features/pets/media/pending_pet_photo.dart';
import 'package:all_pets_journal/features/pets/media/media_storage_service_stub.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker.dart';
import 'package:all_pets_journal/features/pets/media/pet_photo_picker_provider.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_profile_draft.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_vision_client.dart';
import 'package:all_pets_journal/features/pets/profile_draft/pet_vision_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

Future<void> _pumpAiApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...seededPersistenceOverrides(), ...overrides],
      child: const AllPetsJournalApp(initialLocation: '/ai'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('主导航仅显示首页、日历、小万、我的', (tester) async {
    await _pumpAiApp(tester);

    final destinations = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .toList();
    expect(destinations.map((item) => item.label), ['首页', '日历', '小万', '我的']);
    expect(find.byKey(const Key('nav-ai')), findsOneWidget);
    expect(find.byKey(const Key('nav-guides')), findsNothing);
    expect(find.text('攻略'), findsNothing);
  });

  testWidgets('小万 route 显示准确的产品壳和服务状态', (tester) async {
    await _pumpAiApp(tester);

    expect(find.byKey(const Key('ai-page')), findsOneWidget);
    expect(find.text('小万'), findsWidgets);
    expect(find.text('AI 创作'), findsNothing);
    expect(find.byKey(const Key('ai-unavailable-status')), findsOneWidget);
    expect(find.byKey(const Key('ai-privacy-note')), findsOneWidget);
    expect(find.byType(XiaowanMark), findsOneWidget);
  });

  testWidgets('小万使用柔和的灵感区与本页隐私说明', (tester) async {
    await _pumpAiApp(tester);

    expect(find.byKey(const Key('xiaowan-capability-grid')), findsOneWidget);
    expect(find.byKey(const Key('xiaowan-suggestion-grid')), findsOneWidget);
    expect(find.byKey(const Key('xiaowan-suggestion-card-0')), findsOneWidget);
    expect(find.byKey(const Key('xiaowan-composer-surface')), findsOneWidget);
    expect(find.text('陪你把日常变成灵感。'), findsOneWidget);
    expect(find.text('聊点什么？'), findsOneWidget);
    expect(find.text('只使用你选择的内容，不会自动上传。'), findsOneWidget);
    expect(find.text('你没有主动选择的内容，小万不会读取或上传。'), findsNothing);
    expect(find.textContaining('AI 请求'), findsNothing);
  });

  testWidgets('灵感建议以文字为主且不重复显示小万闪光图形', (tester) async {
    await _pumpAiApp(tester);

    for (var index = 0; index < 4; index++) {
      final suggestion = find.byKey(Key('xiaowan-suggestion-card-$index'));
      expect(suggestion, findsOneWidget);
      expect(
        find.descendant(of: suggestion, matching: find.byType(AiSparklesIcon)),
        findsNothing,
      );
    }
  });

  testWidgets('灵感建议使用等宽单列并保留舒适垂直间距', (tester) async {
    await _pumpAiApp(tester);

    final cards = [
      for (var index = 0; index < 4; index++)
        tester.getRect(find.byKey(Key('xiaowan-suggestion-card-$index'))),
    ];

    for (final card in cards.skip(1)) {
      expect(card.left, closeTo(cards.first.left, 0.5));
      expect(card.right, closeTo(cards.first.right, 0.5));
    }
    for (var index = 1; index < cards.length; index++) {
      expect(
        cards[index].top - cards[index - 1].bottom,
        greaterThanOrEqualTo(10),
      );
    }
  });

  testWidgets('灵感建议文字使用柔和颜色与较轻字重', (tester) async {
    await _pumpAiApp(tester);

    final text = tester.widget<Text>(find.text('这几天能拍成什么故事？'));
    expect(text.style?.fontWeight, FontWeight.w500);
    expect(text.style?.color, isNot(AppColors.ink));
    expect(text.style?.color, isNotNull);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('灵感建议在 ${width.toInt()}px 下保持单列且无横向溢出', (tester) async {
      await _pumpAiApp(tester, size: Size(width, 844));

      final cards = [
        for (var index = 0; index < 4; index++)
          tester.getRect(find.byKey(Key('xiaowan-suggestion-card-$index'))),
      ];
      for (final card in cards) {
        expect(card.left, closeTo(cards.first.left, 0.5));
        expect(card.right, closeTo(cards.first.right, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('小万首屏各内容块保留清晰的垂直呼吸间距', (tester) async {
    await _pumpAiApp(tester);

    final headerBottom = tester
        .getBottomLeft(find.byKey(const Key('xiaowan-header')))
        .dy;
    final introTop = tester
        .getTopLeft(find.byKey(const Key('xiaowan-intro-card')))
        .dy;
    final introBottom = tester
        .getBottomLeft(find.byKey(const Key('xiaowan-intro-card')))
        .dy;
    final suggestionTitleTop = tester
        .getTopLeft(find.byKey(const Key('xiaowan-suggestion-title')))
        .dy;
    final suggestionGridBottom = tester
        .getBottomLeft(find.byKey(const Key('xiaowan-suggestion-grid')))
        .dy;
    final privacyTop = tester
        .getTopLeft(find.byKey(const Key('ai-privacy-note')))
        .dy;

    expect(introTop - headerBottom, greaterThanOrEqualTo(28));
    expect(suggestionTitleTop - introBottom, greaterThanOrEqualTo(28));
    expect(privacyTop - suggestionGridBottom, greaterThanOrEqualTo(28));
  });

  testWidgets('建议 prompt 只填入 composer 不会自动发送', (tester) async {
    await _pumpAiApp(tester);

    await tester.tap(find.byKey(const Key('ai-suggestion-1')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('ai-composer-field')),
    );
    expect(field.controller?.text, '想一个 3 镜头小脚本');
    expect(find.byType(AiMessageBubble), findsNothing);
  });

  testWidgets('输入聚焦时显示轻量完成入口并可收起键盘', (tester) async {
    await _pumpAiApp(tester);

    await tester.tap(find.byKey(const Key('ai-composer-field')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('ai-composer-field')),
    );
    expect(field.focusNode?.hasFocus, isTrue);
    expect(find.byKey(const Key('xiaowan-keyboard-toolbar')), findsOneWidget);
    expect(find.byKey(const Key('xiaowan-keyboard-done')), findsOneWidget);

    await tester.tap(find.byKey(const Key('xiaowan-keyboard-done')));
    await tester.pump();

    expect(field.focusNode?.hasFocus, isFalse);
    expect(find.byKey(const Key('xiaowan-keyboard-toolbar')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点按 composer 外部可收起键盘', (tester) async {
    await _pumpAiApp(tester);

    await tester.tap(find.byKey(const Key('ai-composer-field')));
    await tester.pump();
    final field = tester.widget<TextField>(
      find.byKey(const Key('ai-composer-field')),
    );
    expect(field.focusNode?.hasFocus, isTrue);

    await tester.tapAt(const Offset(8, 8));
    await tester.pump();

    expect(field.focusNode?.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('输入聚焦时建议和附件操作仍可使用', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );

    await tester.tap(find.byKey(const Key('ai-composer-field')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai-suggestion-1')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('ai-composer-field')),
    );
    expect(field.controller?.text, '想一个 3 镜头小脚本');
    expect(find.byType(AiMessageBubble), findsNothing);

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(picker.pickCalls, 1);
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);
    expect(field.controller?.text, '想一个 3 镜头小脚本');
    expect(field.focusNode?.hasFocus, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('配置真实 service 后发送一次并只展示真实返回', (tester) async {
    final service = _ReplyingAiCreativeService();
    await _pumpAiApp(
      tester,
      overrides: [aiCreativeServiceProvider.overrideWithValue(service)],
    );

    await tester.enterText(
      find.byKey(const Key('ai-composer-field')),
      '写一段今天的旁白',
    );
    await tester.pump();

    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('ai-send-button')))
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('ai-send-button')));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(find.byType(AiMessageBubble), findsNWidgets(2));
    expect(find.text('写一段今天的旁白'), findsOneWidget);
    expect(find.text('这是后端服务返回的旁白'), findsOneWidget);
  });

  testWidgets('小万未开放时发送禁用但本地照片入口可用', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpAiApp(
      tester,
      overrides: [
        petPhotoPickerProvider.overrideWithValue(_FakePetPhotoPicker([null])),
      ],
    );

    final send = tester.widget<IconButton>(
      find.byKey(const Key('ai-send-button')),
    );
    final attachment = tester.widget<IconButton>(
      find.byKey(const Key('ai-attachment-button')),
    );
    expect(send.onPressed, isNull);
    expect(attachment.onPressed, isNotNull);
    expect(find.bySemanticsLabel('添加照片'), findsOneWidget);
    expect(find.bySemanticsLabel('发送，小万还在准备中'), findsOneWidget);
    expect(find.byType(AiMessageBubble), findsNothing);
    semantics.dispose();
  });

  testWidgets('小万图片按钮可点击并调用相册选择一次', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );

    final attachmentButton = tester.widget<IconButton>(
      find.byKey(const Key('ai-attachment-button')),
    );
    expect(attachmentButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(picker.pickCalls, 1);
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);
    expect(find.text('照片草稿'), findsOneWidget);
    expect(find.text('仅本页保留'), findsOneWidget);
  });

  testWidgets('不支持本地选图的平台准确禁用照片入口', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpAiApp(
      tester,
      overrides: [
        petPhotoPickerProvider.overrideWithValue(_UnsupportedPetPhotoPicker()),
      ],
    );

    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('ai-attachment-button')))
          .onPressed,
      isNull,
    );
    expect(find.bySemanticsLabel('添加照片，当前平台暂不支持'), findsOneWidget);
    expect(find.text('当前 Web 版本暂不支持添加照片。'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('取消选择不报错也不创建附件', (tester) async {
    final picker = _FakePetPhotoPicker([null]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(picker.pickCalls, 1);
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsNothing);
    expect(find.byKey(const Key('xiaowan-attachment-error')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('点按缩略图替换，取消保留原图且成功后使用新图', (tester) async {
    final picker = _FakePetPhotoPicker([
      _photo(fileName: 'photo-a.png'),
      null,
      _photo(
        fileName: 'photo-b.png',
        encodedBytes:
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL2WQAAAABJRU5ErkJggg==',
      ),
    ]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();
    var image = tester.widget<Image>(
      find.byKey(const Key('xiaowan-attachment-image')),
    );
    final originalBytes = List<int>.from((image.image as MemoryImage).bytes);

    await tester.tap(find.byKey(const Key('replace-xiaowan-attachment-0')));
    await tester.pumpAndSettle();
    image = tester.widget<Image>(
      find.byKey(const Key('xiaowan-attachment-image')),
    );
    expect((image.image as MemoryImage).bytes, orderedEquals(originalBytes));

    await tester.tap(find.byKey(const Key('replace-xiaowan-attachment-0')));
    await tester.pumpAndSettle();
    image = tester.widget<Image>(
      find.byKey(const Key('xiaowan-attachment-image')),
    );
    expect(
      (image.image as MemoryImage).bytes,
      isNot(orderedEquals(originalBytes)),
    );
    expect(picker.pickCalls, 3);
  });

  testWidgets('小万可连续添加多张照片并保留输入文字', (tester) async {
    final picker = _FakePetPhotoPicker([
      _photo(fileName: 'photo-a.png'),
      _photo(fileName: 'photo-b.png'),
      _photo(fileName: 'photo-c.png'),
    ]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    const draftText = '帮我把这些照片串成一个小故事';
    await tester.enterText(
      find.byKey(const Key('ai-composer-field')),
      draftText,
    );

    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byKey(const Key('ai-attachment-button')));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-2')),
      findsOneWidget,
    );
    expect(find.text('3/9 张'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      draftText,
    );
    expect(picker.pickCalls, 3);
  });

  testWidgets('小万照片上限为九张且不再打开相册', (tester) async {
    final picker = _FakePetPhotoPicker([
      for (var index = 0; index < 10; index++)
        _photo(fileName: 'photo-$index.png'),
    ]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );

    for (var index = 0; index < 9; index++) {
      await tester.tap(find.byKey(const Key('ai-attachment-button')));
      await tester.pumpAndSettle();
    }

    expect(
      tester.widget<AiComposer>(find.byType(AiComposer)).attachments,
      hasLength(9),
    );
    expect(find.text('9/9 张'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('ai-attachment-button')))
          .onPressed,
      isNull,
    );
    expect(find.bySemanticsLabel('最多添加 9 张照片'), findsOneWidget);
    expect(picker.pickCalls, 9);
  });

  testWidgets('可删除其中一张而不影响其他照片与文字', (tester) async {
    final picker = _FakePetPhotoPicker([
      _photo(fileName: 'photo-a.png'),
      _photo(fileName: 'photo-b.png'),
      _photo(fileName: 'photo-c.png'),
    ]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.enterText(find.byKey(const Key('ai-composer-field')), '保留这段话');
    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byKey(const Key('ai-attachment-button')));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const Key('remove-xiaowan-attachment-1')));
    await tester.pump();

    expect(find.text('2/9 张'), findsOneWidget);
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-2')),
      findsNothing,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      '保留这段话',
    );
    expect(
      tester
          .widget<AiComposer>(find.byType(AiComposer))
          .attachments
          .map((attachment) => attachment.originalFileName),
      ['photo-a.png', 'photo-c.png'],
    );
  });

  testWidgets('继续添加时取消选择不丢失现有附件', (tester) async {
    final picker = _FakePetPhotoPicker([_photo(), null]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(find.text('1/9 张'), findsOneWidget);
    expect(
      find.byKey(const Key('xiaowan-attachment-thumbnail-0')),
      findsOneWidget,
    );
    expect(picker.pickCalls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('移除照片后预览清空且添加入口仍可用', (tester) async {
    final semantics = tester.ensureSemantics();
    final picker = _FakePetPhotoPicker([_photo()]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('更换第 1 张照片'), findsOneWidget);
    expect(find.bySemanticsLabel('移除第 1 张照片'), findsOneWidget);
    await tester.tap(find.byKey(const Key('remove-xiaowan-attachment-0')));
    await tester.pump();

    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsNothing);
    expect(find.bySemanticsLabel('添加照片'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('ai-attachment-button')))
          .onPressed,
      isNotNull,
    );
    semantics.dispose();
  });

  testWidgets('文字与照片互相不覆盖', (tester) async {
    final picker = _FakePetPhotoPicker([_photo(), _photo()]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    const firstText = '帮我看看它今天适合拍什么';
    await tester.enterText(
      find.byKey(const Key('ai-composer-field')),
      firstText,
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      firstText,
    );
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('ai-composer-field')),
      '先选照片后也能继续输入',
    );
    await tester.pump();
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);
  });

  testWidgets('选择照片不调用 AI 或 PetVision 也不伪造消息', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    final ai = _CountingAiCreativeService();
    final vision = _CountingPetVisionClient();
    await _pumpAiApp(
      tester,
      overrides: [
        petPhotoPickerProvider.overrideWithValue(picker),
        aiCreativeServiceProvider.overrideWithValue(ai),
        petVisionClientProvider.overrideWithValue(vision),
      ],
    );

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(ai.calls, 0);
    expect(vision.calls, 0);
    expect(find.byType(AiMessageBubble), findsNothing);
    expect(find.byKey(const Key('ai-send-button')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('ai-send-button')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('附件选择失败显示可理解提示且不关闭页面', (tester) async {
    await _pumpAiApp(
      tester,
      overrides: [
        petPhotoPickerProvider.overrideWithValue(_FailingPetPhotoPicker()),
      ],
    );

    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(find.text('这张照片暂时没能添加，再试一张吧。'), findsOneWidget);
    expect(find.byKey(const Key('ai-page')), findsOneWidget);
    expect(find.byType(AiMessageBubble), findsNothing);
  });

  testWidgets('小万页销毁时相册返回不会使用已释放状态', (tester) async {
    final picker = _PendingPetPhotoPicker();
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pump();

    await tester.pumpWidget(const SizedBox.shrink());
    picker.complete(_photo());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('附件草稿不跨页面生命周期伪造持久化', (tester) async {
    final firstPicker = _FakePetPhotoPicker([_photo()]);
    await _pumpAiApp(
      tester,
      overrides: [petPhotoPickerProvider.overrideWithValue(firstPicker)],
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...seededPersistenceOverrides(),
          petPhotoPickerProvider.overrideWithValue(_FakePetPhotoPicker([null])),
        ],
        child: const AllPetsJournalApp(initialLocation: '/ai'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsNothing);
  });

  testWidgets('小万草稿在页面释放后不持久化且不产生媒体记录', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final firstPicker = _FakePetPhotoPicker([
      _photo(fileName: 'draft-a.png'),
      _photo(fileName: 'draft-b.png'),
      _photo(fileName: 'draft-c.png'),
    ]);
    final ai = _CountingAiCreativeService();

    await _pumpAiApp(
      tester,
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        mediaStorageServiceProvider.overrideWithValue(
          const UnsupportedMediaStorageService(),
        ),
        petPhotoPickerProvider.overrideWithValue(firstPicker),
        aiCreativeServiceProvider.overrideWithValue(ai),
      ],
    );
    await tester.enterText(
      find.byKey(const Key('ai-composer-field')),
      '保留文字草稿',
    );
    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byKey(const Key('ai-attachment-button')));
      await tester.pumpAndSettle();
    }
    expect(firstPicker.pickCalls, 3);
    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsWidgets);
    expect(ai.calls, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...seededPersistenceOverrides(),
          appDatabaseProvider.overrideWithValue(database),
          mediaStorageServiceProvider.overrideWithValue(
            const UnsupportedMediaStorageService(),
          ),
          petPhotoPickerProvider.overrideWithValue(_FakePetPhotoPicker([null])),
          aiCreativeServiceProvider.overrideWithValue(ai),
        ],
        child: const AllPetsJournalApp(initialLocation: '/ai'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsNothing);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('ai-composer-field')))
          .controller
          ?.text,
      isEmpty,
    );
    expect(await _countRows(database, 'media_assets'), 0);
    expect(await _countRows(database, 'pet_record_media'), 0);
    expect(
      await _countRows(database, 'pets', where: 'avatar_media_id IS NOT NULL'),
      0,
    );
    expect(ai.calls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('带照片的小万 composer 在 320px 下无横向溢出', (tester) async {
    final picker = _FakePetPhotoPicker([_photo()]);
    await _pumpAiApp(
      tester,
      size: const Size(320, 700),
      overrides: [petPhotoPickerProvider.overrideWithValue(picker)],
    );
    await tester.tap(find.byKey(const Key('ai-attachment-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('xiaowan-attachment-preview')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ai-composer-field')));
    await tester.pump();
    expect(find.byKey(const Key('xiaowan-keyboard-toolbar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('附件 controller 防止并发重复打开相册', () async {
    final picker = _PendingPetPhotoPicker();
    final controller = XiaowanAttachmentController(picker);
    addTearDown(controller.dispose);

    final first = controller.pickPhoto();
    final second = controller.pickPhoto();
    expect(picker.pickCalls, 1);
    picker.complete(_photo());
    await Future.wait([first, second]);

    expect(controller.attachment?.originalFileName, 'xiaowan-attachment.png');
  });

  test('附件 controller 达到九张后明确拒绝第十次选择', () async {
    final picker = _FakePetPhotoPicker([
      for (var index = 0; index < 10; index++)
        _photo(fileName: 'photo-$index.png'),
    ]);
    final controller = XiaowanAttachmentController(picker);
    addTearDown(controller.dispose);

    for (var index = 0; index < 9; index++) {
      await controller.pickPhoto();
    }
    await controller.pickPhoto();

    expect(controller.attachments, hasLength(9));
    expect(picker.pickCalls, 9);
    expect(controller.canAddPhoto, isFalse);
    expect(controller.errorMessage, '最多添加 9 张照片');
  });

  test('Unavailable service 返回 typed unavailable event', () async {
    const service = UnavailableAiCreativeService();
    final events = await service
        .sendMessage(
          AiCreativeRequest(
            requestId: 'request-unavailable',
            conversationId: 'conversation-local-draft',
            userMessageId: 'message-unavailable',
            userMessage: '给我一个拍摄主题',
            mode: AiCreativeMode.videoIdea,
            selectedRecordIds: const ['record-explicitly-selected'],
          ),
        )
        .toList();

    expect(events, hasLength(1));
    final failure = events.single as AiChatFailed;
    expect(failure.code, AiCreativeFailureCode.serviceNotConfigured);
    expect(failure.message, '小万还在准备中。');
  });

  test('AI feature 不包含 provider key 或 provider URL', () {
    final files = Directory('lib/features/ai')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    final source = files.map((file) => file.readAsStringSync()).join('\n');

    expect(
      RegExp(
        r'(OPENAI_API_KEY|ANTHROPIC_API_KEY|GEMINI_API_KEY|sk-[A-Za-z0-9])',
        caseSensitive: false,
      ).hasMatch(source),
      isFalse,
    );
    expect(
      RegExp(r'https?://', caseSensitive: false).hasMatch(source),
      isFalse,
    );
  });

  testWidgets('AI page 在 320px 宽度下无横向溢出', (tester) async {
    await _pumpAiApp(tester, size: const Size(320, 700));

    expect(find.byKey(const Key('ai-page')), findsOneWidget);
    expect(find.byKey(const Key('ai-composer-field')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('用户和助手气泡使用独立左右聊天语法', (tester) async {
    final now = DateTime(2026, 8, 22, 12);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AiMessageBubble(
                message: AiChatMessage(
                  id: 'user',
                  role: AiChatRole.user,
                  content: '用户消息',
                  createdAt: now,
                ),
              ),
              AiMessageBubble(
                message: AiChatMessage(
                  id: 'assistant',
                  role: AiChatRole.assistant,
                  content: '助手消息',
                  createdAt: now,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getCenter(find.byKey(const Key('ai-message-user'))).dx,
      greaterThan(
        tester.getCenter(find.byKey(const Key('ai-message-assistant'))).dx,
      ),
    );
  });
}

Future<int> _countRows(
  AppDatabase database,
  String table, {
  String? where,
}) async {
  final suffix = where == null ? '' : ' WHERE $where';
  return (await database
          .customSelect('SELECT COUNT(*) AS value FROM $table$suffix')
          .getSingle())
      .read<int>('value');
}

PendingPetPhoto _photo({
  String fileName = 'xiaowan-attachment.png',
  String encodedBytes =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
}) => PendingPetPhoto(
  bytes: Uint8List.fromList(base64Decode(encodedBytes)),
  originalFileName: fileName,
  mimeType: 'image/png',
  width: 1,
  height: 1,
);

class _FakePetPhotoPicker implements PetPhotoPicker {
  _FakePetPhotoPicker(this.results);

  final List<PendingPetPhoto?> results;
  int pickCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async {
    pickCalls += 1;
    return results.removeAt(0);
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

class _FailingPetPhotoPicker implements PetPhotoPicker {
  @override
  bool get isSupported => true;

  @override
  Future<PendingPetPhoto?> pickFromGallery() {
    throw const PetPhotoPickerException('technical decode detail');
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

class _UnsupportedPetPhotoPicker implements PetPhotoPicker {
  @override
  bool get isSupported => false;

  @override
  Future<PendingPetPhoto?> pickFromGallery() async => null;

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

class _PendingPetPhotoPicker implements PetPhotoPicker {
  final _completer = Completer<PendingPetPhoto?>();
  int pickCalls = 0;

  @override
  bool get isSupported => true;

  void complete(PendingPetPhoto? photo) => _completer.complete(photo);

  @override
  Future<PendingPetPhoto?> pickFromGallery() {
    pickCalls += 1;
    return _completer.future;
  }

  @override
  Future<PendingPetPhoto?> recoverLostPhoto() async => null;
}

class _CountingAiCreativeService implements AiCreativeService {
  int calls = 0;

  @override
  AiServiceAvailability get availability => AiServiceAvailability.configured;

  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) {
    calls += 1;
    return const Stream.empty();
  }
}

class _ReplyingAiCreativeService implements AiCreativeService {
  int calls = 0;

  @override
  AiServiceAvailability get availability => AiServiceAvailability.configured;

  @override
  Stream<AiChatEvent> sendMessage(AiCreativeRequest request) async* {
    calls += 1;
    yield AiChatStarted(conversationId: request.conversationId);
    yield AiChatCompleted(
      response: AiCreativeResponse(
        conversationId: request.conversationId,
        messageId: 'assistant-from-service',
        assistantText: '这是后端服务返回的旁白',
        createdAt: DateTime.utc(2026, 9, 1, 8),
      ),
    );
  }
}

class _CountingPetVisionClient implements PetVisionClient {
  int calls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<PetVisionDraftResponse> createDraft(PetVisionRequest request) {
    calls += 1;
    return Future.value(
      const PetVisionDraftResponse(unavailableFields: <PetProfileDraftField>{}),
    );
  }
}
