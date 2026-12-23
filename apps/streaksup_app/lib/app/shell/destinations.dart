import 'package:design_system/design_system.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/routes.dart';

/// The pages in the navigation.
enum Destination {
  overview(Routes.overview, AppIcons.home),
  habits(Routes.habits, AppIcons.habits),
  calendar(Routes.calendar, AppIcons.calendar),
  analytics(Routes.analytics, AppIcons.chart),
  challenges(Routes.challenges, AppIcons.target),
  achievements(Routes.achievements, AppIcons.trophy),
  settings(Routes.settings, AppIcons.settings);

  new(this.path, this.icon);

  final String path;
  final AppIcons icon;

  /// The destination that [location] belongs to. A habit belongs to
  /// [habits].
  static Destination? of(String location) => location == Routes.overview
      ? overview
      : values.skip(1).where((d) => location.startsWith(d.path)).firstOrNull;

  String label(AppLocalizations l10n) => switch (this) {
    overview => l10n.overview,
    habits => l10n.myHabits,
    calendar => l10n.calendar,
    analytics => l10n.analytics,
    challenges => l10n.challenges,
    achievements => l10n.achievements,
    settings => l10n.settings,
  };
}
