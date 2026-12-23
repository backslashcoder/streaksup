// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'analytics_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AnalyticsLocalizationsEn extends AnalyticsLocalizations {
  AnalyticsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Analytics';

  @override
  String get subtitle => 'A clearer picture of how you’re showing up.';

  @override
  String get weeklyConsistency => 'Weekly consistency';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get monthlyConsistency => 'Monthly consistency';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get overallCompletion => 'Overall completion';

  @override
  String get allScheduledDays => 'All scheduled days';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get currentStreakCaption => 'Days with at least one completion';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get longestStreakCaption => 'Your personal best';

  @override
  String get bestHabit => 'Best performing habit';

  @override
  String get noActiveHabits => 'No active habits yet';

  @override
  String get weeklyTrend => 'Weekly trend';

  @override
  String get weeklyTrendCaption => 'Select a bar to see that day’s activity.';

  @override
  String get heatmap => 'Activity heatmap';

  @override
  String get heatmapCaption => 'Completion density over the last 28 days.';

  @override
  String days(int count) {
    return '$count days';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String heatmapDay(String date, int done, int planned) {
    return '$date, $done of $planned complete';
  }

  @override
  String heatmapSummary(String date, int done, int planned) {
    return '$date · $done/$planned completed';
  }
}
