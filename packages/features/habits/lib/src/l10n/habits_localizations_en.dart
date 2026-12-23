// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'habits_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class HabitsLocalizationsEn extends HabitsLocalizations {
  HabitsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'My Habits';

  @override
  String get categoryMindfulness => 'Mindfulness';

  @override
  String get categoryLearning => 'Learning';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryMovement => 'Movement';

  @override
  String get categoryPersonal => 'Personal';

  @override
  String get createHabit => 'Create a habit';

  @override
  String get editHabit => 'Edit habit';

  @override
  String get editorSubtitle => 'Start small and make it yours.';

  @override
  String get closeEditor => 'Close habit editor';

  @override
  String get nameLabel => 'Habit name';

  @override
  String get namePlaceholder => 'e.g. Read 10 pages';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get descriptionPlaceholder => 'What would you like to do?';

  @override
  String get categoryLabel => 'Category';

  @override
  String get frequencyLabel => 'Frequency';

  @override
  String get frequencyDaily => 'Daily';

  @override
  String get frequencyWeekdays => 'Weekdays';

  @override
  String get frequencyCustom => 'Custom';

  @override
  String get repeatOn => 'Repeat on';

  @override
  String get startDateLabel => 'Start date';

  @override
  String get reminderLabel => 'Reminder (optional)';

  @override
  String get clearReminder => 'Clear reminder';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Color';

  @override
  String iconOption(String icon) {
    return '$icon icon';
  }

  @override
  String colorOption(String color) {
    return '$color color';
  }

  @override
  String get iconSun => 'Sun';

  @override
  String get iconBook => 'Book';

  @override
  String get iconDrop => 'Drop';

  @override
  String get iconWalk => 'Walk';

  @override
  String get iconMoon => 'Moon';

  @override
  String get iconTarget => 'Target';

  @override
  String get iconSpark => 'Spark';

  @override
  String get toneViolet => 'Violet';

  @override
  String get toneMint => 'Mint';

  @override
  String get toneCoral => 'Coral';

  @override
  String get toneBlue => 'Blue';

  @override
  String get toneGold => 'Gold';

  @override
  String get cancel => 'Cancel';

  @override
  String get saveHabit => 'Save habit';

  @override
  String get habitAdded => 'New habit added.';

  @override
  String get habitUpdated => 'Habit updated.';
}
