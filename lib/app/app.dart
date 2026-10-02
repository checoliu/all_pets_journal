import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class AllPetsJournalApp extends ConsumerWidget {
  const AllPetsJournalApp({this.initialLocation = '/home', super.key});

  final String initialLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider(initialLocation));
    return MaterialApp.router(
      title: '万宠日记',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('zh', 'CN'), Locale('en')],
      routerConfig: router,
    );
  }
}
