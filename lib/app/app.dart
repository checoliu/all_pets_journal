import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/persistence/bootstrap/app_bootstrap_state.dart';
import '../core/persistence/persistence_providers.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/status_views.dart';
import '../features/onboarding/database_recovery_page.dart';
import 'router.dart';

class AllPetsJournalApp extends ConsumerWidget {
  const AllPetsJournalApp({this.initialLocation = '/splash', super.key});

  final String initialLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(appBootstrapProvider);
    if (bootstrap.status == AppBootstrapStatus.loading) {
      return MaterialApp(
        title: '万宠日记',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: SafeArea(child: AppLoadingView(label: '正在读取本地档案…')),
        ),
      );
    }
    if (bootstrap.status == AppBootstrapStatus.recoveryRequired ||
        bootstrap.status == AppBootstrapStatus.fatalError) {
      return MaterialApp(
        title: '万宠日记',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: DatabaseRecoveryPage(state: bootstrap),
      );
    }
    final router = ref.watch(
      appRouterProvider(
        bootstrap.status == AppBootstrapStatus.empty
            ? '/first-launch'
            : initialLocation,
      ),
    );
    return MaterialApp.router(
      title: '万宠日记',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
