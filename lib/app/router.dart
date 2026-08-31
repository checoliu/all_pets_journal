import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai/presentation/ai_page.dart';
import '../features/authentication/auth_page.dart';
import '../features/calendar/calendar_page.dart';
import '../features/care/presentation/care_history_page.dart';
import '../features/home/home_page.dart';
import '../features/onboarding/splash_page.dart';
import '../features/onboarding/first_launch_page.dart';
import '../features/pets/add_pet_page.dart';
import '../features/pets/all_pets_page.dart';
import '../features/pets/edit_pet_page.dart';
import '../features/pets/pet_breed_selector_page.dart';
import '../features/pets/pet_profile_page.dart';
import '../features/pets/pet_species_page.dart';
import '../features/pets/profile_draft/pet_profile_draft_review_page.dart';
import '../features/pets/media/pending_pet_photo.dart';
import '../features/profile/profile_page.dart';
import '../features/records/add_record_page.dart';
import '../features/reminders/reminders_page.dart';
import '../features/settings/help_feedback_page.dart';
import '../core/persistence/bootstrap/app_bootstrap_state.dart';
import '../core/persistence/persistence_providers.dart';
import '../core/widgets/status_views.dart';
import '../features/onboarding/database_recovery_page.dart';
import '../models/pet_breed_option.dart';
import 'app_shell.dart';

final appRouterProvider = Provider.family<GoRouter, String>((
  ref,
  initialLocation,
) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _AppBootstrapGate(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/splash',
            builder: (context, state) => const SplashPage(),
          ),
          GoRoute(
            path: '/first-launch',
            builder: (context, state) => const FirstLaunchPage(),
          ),
          GoRoute(
            path: '/local-mode',
            builder: (context, state) => const LocalModePage(),
          ),
          GoRoute(
            path: '/pets/select',
            builder: (context, state) =>
                PetSpeciesPage(origin: state.uri.queryParameters['origin']),
          ),
          GoRoute(
            path: '/pets/add',
            builder: (context, state) => AddPetPage(
              speciesCode: state.uri.queryParameters['species'],
              origin: state.uri.queryParameters['origin'],
            ),
          ),
          GoRoute(
            path: '/pets/breeds',
            builder: (context, state) => PetBreedSelectorPage(
              speciesCode: state.uri.queryParameters['species'],
              initialSelection: state.extra as PetBreedSelection?,
            ),
          ),
          GoRoute(
            path: '/pets/manage',
            builder: (context, state) => const AllPetsPage(),
          ),
          GoRoute(
            path: '/pets/profile',
            builder: (context, state) => const PetProfilePage(),
          ),
          GoRoute(
            path: '/pets/profile-draft-preview',
            builder: (context, state) => PetProfileDraftReviewPage(
              initialPhoto: state.extra as PendingPetPhoto?,
            ),
          ),
          GoRoute(
            path: '/pets/:petId/edit',
            builder: (context, state) =>
                EditPetPage(petId: state.pathParameters['petId']!),
          ),
          GoRoute(
            path: '/records/add',
            builder: (context, state) =>
                AddRecordPage(initialType: state.uri.queryParameters['type']),
          ),
          GoRoute(
            path: '/reminders',
            builder: (context, state) => const RemindersPage(),
          ),
          GoRoute(
            path: '/help-feedback',
            builder: (context, state) => const HelpFeedbackPage(),
          ),
          GoRoute(
            path: '/care/history',
            builder: (context, state) => const CareHistoryPage(),
          ),
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) =>
                AppShell(navigationShell: navigationShell),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/home',
                    pageBuilder: (context, state) =>
                        const NoTransitionPage(child: HomePage()),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/calendar',
                    pageBuilder: (context, state) =>
                        const NoTransitionPage(child: CalendarPage()),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/ai',
                    pageBuilder: (context, state) =>
                        const NoTransitionPage(child: AiPage()),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/profile',
                    pageBuilder: (context, state) =>
                        const NoTransitionPage(child: ProfilePage()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('页面未找到')),
      body: Center(child: Text(state.error?.toString() ?? '这个页面暂时不存在')),
    ),
  );
});

class _AppBootstrapGate extends ConsumerWidget {
  const _AppBootstrapGate({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(appBootstrapProvider);
    return switch (bootstrap.status) {
      AppBootstrapStatus.loading => const Scaffold(
        body: SafeArea(child: AppLoadingView(label: '正在读取本地档案…')),
      ),
      AppBootstrapStatus.recoveryRequired ||
      AppBootstrapStatus.fatalError => DatabaseRecoveryPage(state: bootstrap),
      AppBootstrapStatus.empty when !_isEmptyWorkspaceRoute(location) =>
        const FirstLaunchPage(),
      AppBootstrapStatus.empty || AppBootstrapStatus.ready => child,
    };
  }

  static bool _isEmptyWorkspaceRoute(String location) {
    return location == '/first-launch' ||
        location == '/pets/select' ||
        location == '/pets/add' ||
        location == '/pets/breeds' ||
        location == '/pets/profile-draft-preview';
  }
}
