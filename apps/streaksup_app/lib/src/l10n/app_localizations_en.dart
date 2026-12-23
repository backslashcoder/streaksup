// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'StreaksUp';

  @override
  String get workspace => 'Workspace';

  @override
  String get workspaceCaps => 'WORKSPACE';

  @override
  String get mainNavigation => 'Main navigation';

  @override
  String get home => 'StreaksUp home';

  @override
  String get overview => 'Overview';

  @override
  String get myHabits => 'My Habits';

  @override
  String get calendar => 'Calendar';

  @override
  String get analytics => 'Analytics';

  @override
  String get challenges => 'Challenges';

  @override
  String get achievements => 'Achievements';

  @override
  String get settings => 'Settings';

  @override
  String get habitDetails => 'Habit details';

  @override
  String get tabHome => 'Home';

  @override
  String get tabHabits => 'Habits';

  @override
  String get tabProgress => 'Progress';

  @override
  String get tabProfile => 'Profile';

  @override
  String get openProfile => 'Open profile';

  @override
  String get personalWorkspace => 'Personal workspace';

  @override
  String get mottoFirst => 'Small habits.';

  @override
  String get mottoSecond => 'Bigger days.';

  @override
  String get reminders => 'Reminders';

  @override
  String get upcomingReminders => 'Upcoming reminders';

  @override
  String get closeReminders => 'Close reminders';

  @override
  String get upcomingRemindersCaption => 'A look at the rest of your day.';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name.';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name.';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name.';
  }

  @override
  String get overviewSubtitle =>
      'Your consistency is paying off. Let’s make today count.';

  @override
  String get newHabit => 'New habit';

  @override
  String get todaysProgress => 'TODAY’S PROGRESS';

  @override
  String heroCountLead(int done, int total) {
    return '$done of $total habits';
  }

  @override
  String get heroCountTail => 'complete';

  @override
  String get heroNone => 'Add a habit to take your first step.';

  @override
  String get heroAll => 'You showed up for every habit today.';

  @override
  String get heroSome => 'Small steps add up. Keep showing up for yourself.';

  @override
  String get heroComplete => 'Complete';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String get currentStreak => 'Current streak';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get currentStreakCaption => 'Keep the momentum';

  @override
  String get totalCompletions => 'Total completions';

  @override
  String get totalCompletionsCaption => 'Habits checked off';

  @override
  String get weeklyConsistency => 'Weekly consistency';

  @override
  String get weeklyConsistencyCaption => 'Across the last 7 days';

  @override
  String get todaysHabits => 'Today’s habits';

  @override
  String get todaysHabitsCaption => 'A little progress goes a long way.';

  @override
  String get viewAll => 'View all';

  @override
  String get weeklyChartCaption => 'How you showed up this week.';

  @override
  String get recentAchievements => 'Recent achievements';

  @override
  String get welcome => 'Welcome to the StreaksUp demo.';

  @override
  String get startupErrorTitle => 'StreaksUp couldn’t start';

  @override
  String get startupErrorBody => 'Reload the page to try again.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'This address doesn’t lead anywhere.';

  @override
  String get backToOverview => 'Back to Overview';
}
