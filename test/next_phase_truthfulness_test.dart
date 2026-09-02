import 'package:all_pets_journal/app/app.dart';
import 'package:all_pets_journal/features/pets/widgets/persisted_pet_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_persistence.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  required String initialLocation,
}) async {
  tester.view.physicalSize = const Size(390, 844);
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

void main() {
  testWidgets('本地模式准确说明记录提醒和照护已持久化', (tester) async {
    await _pumpApp(tester, initialLocation: '/local-mode');

    expect(find.textContaining('记录、提醒与照护数据保存在当前设备'), findsOneWidget);
    expect(find.textContaining('将在后续阶段完成持久化'), findsNothing);
  });

  testWidgets('今日照护不再把持久化数据描述为重启恢复的演示数据', (tester) async {
    await _pumpApp(tester, initialLocation: '/home');

    expect(find.textContaining('保存在当前设备'), findsWidgets);
    expect(find.textContaining('本地演示，重启后恢复'), findsNothing);
  });

  testWidgets('照护历史不再把持久化数据描述为重启恢复的演示数据', (tester) async {
    await _pumpApp(tester, initialLocation: '/care/history');

    expect(find.textContaining('照护历史保存在当前设备'), findsOneWidget);
    expect(find.textContaining('App 重启后会恢复初始状态'), findsNothing);
  });

  testWidgets('照片作为可持久化附件入口，而不是记录类型', (tester) async {
    await _pumpApp(tester, initialLocation: '/records/add');

    await tester.tap(find.byKey(const Key('record-type-choice')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('app-choice-options')),
      const Offset(0, -1000),
    );
    await tester.pumpAndSettle();

    expect(find.text('照片'), findsNothing);
    await tester.tap(find.byKey(const Key('cancel-app-choice')));
    await tester.pumpAndSettle();

    expect(find.text('添加照片'), findsOneWidget);
    expect(find.text('暂不可用'), findsNothing);
  });

  for (final entry in <(String, String)>[
    ('/calendar', '日历'),
    ('/reminders', '提醒'),
    ('/records/add', '添加记录'),
    ('/profile', '我的'),
  ]) {
    testWidgets('${entry.$2}页面使用持久化宠物照片组件', (tester) async {
      await _pumpApp(tester, initialLocation: entry.$1);

      expect(find.byType(PersistedPetAvatar), findsWidgets);
    });
  }
}
