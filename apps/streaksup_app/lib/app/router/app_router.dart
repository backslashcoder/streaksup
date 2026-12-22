import 'package:analytics/analytics.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/habits.dart';
import 'package:streaksup_app/app/gallery/component_gallery_page.dart';
import 'package:streaksup_app/app/launch/launch_controller.dart';
import 'package:streaksup_app/app/router/launch_redirect.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/app_shell.dart';
import 'package:streaksup_app/app/shell/fade_through_tabs.dart';
import 'package:streaksup_app/app/shell/onboarding/onboarding_page.dart';
import 'package:streaksup_app/app/shell/placeholder_page.dart';
import 'package:streaksup_app/app/shell/profile_placeholder_page.dart';
import 'package:streaksup_app/app/shell/splash_page.dart';
import 'package:tracking/tracking.dart';

/// Creates the router. Each tab keeps its own navigation stack.
///
/// The placeholders are replaced by the features' own pages, phase by phase.
GoRouter createAppRouter(LaunchController launch) => GoRouter(
  initialLocation: Routes.splash,
  refreshListenable: launch,
  redirect: (context, state) =>
      launchRedirect(launch.stage, state.matchedLocation),
  routes: [
    GoRoute(
      path: Routes.splash,
      pageBuilder: (context, state) =>
          _fadePage(context, state, const SplashPage()),
    ),
    GoRoute(
      path: Routes.onboarding,
      pageBuilder: (context, state) => _fadePage(
        context,
        state,
        OnboardingPage(onDone: launch.completeOnboarding),
      ),
    ),
    if (kDebugMode)
      GoRoute(
        path: Routes.gallery,
        builder: (context, state) => const ComponentGalleryPage(),
      ),
    StatefulShellRoute(
      pageBuilder: (context, state, shell) =>
          _fadePage(context, state, AppShell(navigationShell: shell)),
      navigatorContainerBuilder: (context, shell, children) =>
          FadeThroughTabs(index: shell.currentIndex, children: children),
      branches: [
        _tab(
          Routes.today,
          (context) => PlaceholderPage(
            title: TrackingLocalizations.of(context).title,
            phase: 5,
          ),
        ),
        _tab(
          Routes.habits,
          (context) => PlaceholderPage(
            title: HabitsLocalizations.of(context).title,
            phase: 4,
          ),
        ),
        _tab(
          Routes.insights,
          (context) => PlaceholderPage(
            title: AnalyticsLocalizations.of(context).title,
            phase: 6,
          ),
        ),
        _tab(Routes.profile, (context) => const ProfilePlaceholderPage()),
      ],
    ),
  ],
);

StatefulShellBranch _tab(String path, WidgetBuilder builder) =>
    StatefulShellBranch(
      routes: [
        GoRoute(path: path, builder: (context, state) => builder(context)),
      ],
    );

/// For the steps of the launch, which replace each other. Pages that are
/// pushed use the platform's own transition instead.
Page<void> _fadePage(BuildContext context, GoRouterState state, Widget child) {
  final duration = context.motion.crossfade;
  return CustomTransitionPage(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    child: child,
  );
}
