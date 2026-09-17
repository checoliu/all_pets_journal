import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/app_scaled_icon.dart';
import '../features/ai/presentation/ai_sparkles_icon.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _selectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.warmSurface,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: NavigationBar(
                height: AppIconScale.navigationBarHeightOf(context),
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _selectBranch,
                destinations: const [
                  NavigationDestination(
                    key: Key('nav-home'),
                    icon: AppScaledIcon(
                      Icons.home_outlined,
                      key: Key('nav-home-icon'),
                    ),
                    selectedIcon: AppScaledIcon(
                      Icons.home_rounded,
                      key: Key('nav-home-selected-icon'),
                    ),
                    label: '首页',
                  ),
                  NavigationDestination(
                    key: Key('nav-calendar'),
                    icon: AppScaledIcon(Icons.calendar_today_outlined),
                    selectedIcon: AppScaledIcon(Icons.calendar_month_rounded),
                    label: '日历',
                  ),
                  NavigationDestination(
                    key: Key('nav-ai'),
                    icon: ExcludeSemantics(
                      child: AiSparklesIcon(key: Key('nav-ai-icon')),
                    ),
                    selectedIcon: ExcludeSemantics(
                      child: AiSparklesIcon(
                        key: Key('nav-ai-selected-icon'),
                        filled: true,
                      ),
                    ),
                    label: '小万',
                  ),
                  NavigationDestination(
                    key: Key('nav-profile'),
                    icon: AppScaledIcon(Icons.person_outline_rounded),
                    selectedIcon: AppScaledIcon(Icons.person_rounded),
                    label: '我的',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
