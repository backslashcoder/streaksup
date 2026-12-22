import 'package:analytics/analytics.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/habits.dart';
import 'package:profile/profile.dart';
import 'package:tracking/tracking.dart';

/// The frame around the four tabs.
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: navigationShell.currentIndex,
        // Tapping the current tab returns to its first page.
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: [
          AppNavigationItem(
            icon: AppIcons.today,
            selectedIcon: AppIcons.todayFill,
            label: TrackingLocalizations.of(context).title,
          ),
          AppNavigationItem(
            icon: AppIcons.habits,
            selectedIcon: AppIcons.habitsFill,
            label: HabitsLocalizations.of(context).title,
          ),
          AppNavigationItem(
            icon: AppIcons.insights,
            selectedIcon: AppIcons.insightsFill,
            label: AnalyticsLocalizations.of(context).title,
          ),
          AppNavigationItem(
            icon: AppIcons.profile,
            selectedIcon: AppIcons.profileFill,
            label: ProfileLocalizations.of(context).title,
          ),
        ],
      ),
    );
  }
}
