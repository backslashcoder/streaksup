// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'achievements_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AchievementsLocalizationsEn extends AchievementsLocalizations {
  AchievementsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get title => 'Achievements';

  @override
  String get subtitle =>
      'Celebrate the milestones you’ve earned along the way.';

  @override
  String level(int level) {
    return 'Level $level';
  }

  @override
  String levelSummary(String xp, int unlocked, int total) {
    return '$xp total XP · $unlocked of $total unlocked';
  }

  @override
  String xpToNext(int xp, int level) {
    return '$xp XP to level $level';
  }

  @override
  String get progressLabel => 'Progress';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get locked => 'Locked';

  @override
  String get recentMilestones => 'Recent milestones';

  @override
  String milestone(String name, String description) {
    return '$name · $description';
  }

  @override
  String get noMilestones => 'Keep going to unlock your first badge.';

  @override
  String get recentEmpty => 'Your milestones will appear here.';

  @override
  String get firstStepName => 'First Step';

  @override
  String get firstStepDescription => 'Complete your first habit';

  @override
  String get onARollName => 'On a Roll';

  @override
  String get onARollDescription => 'Reach a 7-day streak';

  @override
  String get habitBuilderName => 'Habit Builder';

  @override
  String get habitBuilderDescription => 'Log 25 habit completions';

  @override
  String get twoWeeksName => 'Two Weeks Strong';

  @override
  String get twoWeeksDescription => 'Reach a 14-day streak';

  @override
  String get centurionName => 'Centurion';

  @override
  String get centurionDescription => 'Log 100 habit completions';

  @override
  String get unstoppableName => 'Unstoppable';

  @override
  String get unstoppableDescription => 'Reach a 30-day streak';
}
