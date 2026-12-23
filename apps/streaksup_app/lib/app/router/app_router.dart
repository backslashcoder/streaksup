import 'package:achievements/achievements.dart';
import 'package:analytics/analytics.dart';
import 'package:auth/auth.dart';
import 'package:challenges/challenges.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/habits.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/overview/overview_page.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/app_shell.dart';
import 'package:streaksup_app/app/shell/new_habit_button.dart';
import 'package:streaksup_app/app/shell/not_found_page.dart';
import 'package:streaksup_app/app/shell/workspace_page.dart';
import 'package:tracking/tracking.dart';

/// Creates the router. [initialLocation] is for tests; a browser starts at
/// the address in its address bar.
GoRouter createAppRouter({String initialLocation = Routes.overview}) =>
    GoRouter(
      initialLocation: initialLocation,
      errorBuilder: (context, state) => const NotFoundPage(),
      routes: [
        ShellRoute(
          builder: (context, state, child) =>
              AppShell(location: state.uri.path, child: child),
          routes: [
            _page(
              Routes.overview,
              (l10n) => l10n.overview,
              (context, state) => const OverviewPage(),
            ),
            _page(
              Routes.habits,
              (l10n) => l10n.myHabits,
              (context, state) => HabitsPage(
                newHabitButton: const NewHabitButton(),
                onOpenHabit: context.openHabit,
              ),
            ),
            _page(
              '${Routes.habits}/:id',
              (l10n) => l10n.habitDetails,
              (context, state) => HabitDetailPage(
                habitId: HabitId(state.pathParameters['id']!),
                onBack: () => context.go(Routes.habits),
                onOpenHabit: context.openHabit,
              ),
            ),
            _page(
              Routes.calendar,
              (l10n) => l10n.calendar,
              (context, state) => CalendarPage(onOpenHabit: context.openHabit),
            ),
            _page(
              Routes.analytics,
              (l10n) => l10n.analytics,
              (context, state) => const AnalyticsPage(),
            ),
            _page(
              Routes.challenges,
              (l10n) => l10n.challenges,
              (context, state) => const ChallengesPage(),
            ),
            _page(
              Routes.achievements,
              (l10n) => l10n.achievements,
              (context, state) => const AchievementsPage(),
            ),
            _page(
              Routes.settings,
              (l10n) => l10n.settings,
              (context, state) => SettingsPage(
                onOpenChallenges: () => context.go(Routes.challenges),
                onOpenAchievements: () => context.go(Routes.achievements),
                onSignIn: () =>
                    context.go(Routes.authMode(AuthMode.signIn.path)),
              ),
            ),
          ],
        ),
        GoRoute(
          path: Routes.auth,
          redirect: (context, state) =>
              _authMode(state) == null ? Routes.overview : null,
          pageBuilder: (context, state) => NoTransitionPage(
            key: state.pageKey,
            child: AuthPage(
              mode: _authMode(state)!,
              onModeChanged: (mode) => context.go(Routes.authMode(mode.path)),
              onBack: () => context.go(Routes.overview),
              onEnter: (name) {
                if (name != null) context.read<ProfileCubit>().rename(name);
                context.go(Routes.overview);
                showToast(context, context.l10n.welcome);
              },
            ),
          ),
        ),
      ],
    );

AuthMode? _authMode(GoRouterState state) => AuthMode.values
    .where((mode) => mode.path == state.pathParameters['mode'])
    .firstOrNull;

GoRoute _page(
  String path,
  String Function(AppLocalizations l10n) title,
  GoRouterWidgetBuilder builder,
) => GoRoute(
  path: path,
  pageBuilder: (context, state) => NoTransitionPage(
    // A new address is a new page, scrolled to the top.
    key: ValueKey(state.uri.path),
    child: Builder(
      builder: (context) => WorkspacePage(
        title: title(context.l10n),
        child: builder(context, state),
      ),
    ),
  ),
);

extension HabitNavigation on BuildContext {
  void openHabit(Habit habit) => go(Routes.habit(habit.id.value));
}
