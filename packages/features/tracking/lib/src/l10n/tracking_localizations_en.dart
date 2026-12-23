// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'tracking_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TrackingLocalizationsEn extends TrackingLocalizations {
  TrackingLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Calendar';

  @override
  String get habitsTitle => 'My Habits';

  @override
  String get habitsSubtitle => 'Make room for the routines that matter.';

  @override
  String get routinesTitle => 'Your routines';

  @override
  String routinesCount(int active, int archived) {
    return '$active active · $archived archived';
  }

  @override
  String get filterActive => 'Active';

  @override
  String get filterArchived => 'Archived';

  @override
  String get searchHabits => 'Search habits';

  @override
  String get allCategories => 'All categories';

  @override
  String get filterByCategory => 'Filter by category';

  @override
  String completion30Days(int percent) {
    return '$percent% completion (30 days)';
  }

  @override
  String dayStreak(int days) {
    return '$days-day streak';
  }

  @override
  String get restore => 'Restore';

  @override
  String get restoreHabit => 'Restore habit';

  @override
  String get archiveHabit => 'Archive habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get habitRestored => 'Habit restored.';

  @override
  String get habitArchived => 'Habit archived.';

  @override
  String get noMatches => 'No habits match this view.';

  @override
  String get noneScheduled => 'No habits scheduled here.';

  @override
  String completeHabit(String name) {
    return 'Complete $name';
  }

  @override
  String undoHabit(String name) {
    return 'Undo $name';
  }

  @override
  String openHabit(String name) {
    return 'Open $name';
  }

  @override
  String get completed => 'Habit completed. Nice work!';

  @override
  String get undone => 'Completion undone.';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get personalBest => 'Personal best';

  @override
  String get completion => 'Completion';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String days(int count) {
    return '$count days';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String get calendarSubtitle => 'See what you’ve done and what’s coming up.';

  @override
  String get habitCalendar => 'Habit calendar';

  @override
  String get completionHistory => 'Completion history';

  @override
  String get weeklyProgress => 'Weekly progress';

  @override
  String dayProgress(int done, int planned) {
    return '$done of $planned scheduled habits complete';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get stateComplete => 'Complete';

  @override
  String get stateInProgress => 'In progress';

  @override
  String get stateMissed => 'Missed';

  @override
  String get stateScheduled => 'Scheduled';

  @override
  String get stateNone => 'No habits';

  @override
  String dayLabel(String date, String state) {
    return '$date: $state';
  }

  @override
  String barLabel(String date, int done, int planned) {
    return '$date: $done of $planned completed';
  }

  @override
  String get habitCompletion => 'Habit completion';

  @override
  String barSummary(String day, int done, int planned) {
    return '$day · $done/$planned done';
  }

  @override
  String get chartPeriod => 'Weekly chart period';

  @override
  String get periodLast => 'Last 7 days';

  @override
  String get periodPrevious => 'Previous 7 days';

  @override
  String get periodEarlier => '14 days earlier';

  @override
  String get remindersOff => 'Reminders are turned off.';

  @override
  String get remindersEmpty => 'Nothing else on your schedule today.';

  @override
  String get habitNotFound => 'This habit no longer exists.';
}
