import 'package:analytics/analytics.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/habits.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/app_shell.dart';
import 'package:streaksup_app/app/shell/appearance_section.dart';
import 'package:streaksup_app/app/shell/placeholder_page.dart';
import 'package:tracking/tracking.dart';

/// Creates the router. Each tab keeps its own navigation stack.
///
/// The placeholders are replaced by the features' own pages, phase by phase.
GoRouter createAppRouter({String initialLocation = Routes.today}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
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
        _tab(
          Routes.profile,
          (context) => PlaceholderPage(
            title: ProfileLocalizations.of(context).title,
            phase: 6,
            child: const AppearanceSection(),
          ),
        ),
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
