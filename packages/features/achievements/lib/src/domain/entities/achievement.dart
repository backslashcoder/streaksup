import 'package:tracking/tracking.dart';

/// A milestone for a number of completions or for the longest streak.
enum Achievement {
  firstStep(completions: 1),
  onARoll(streak: 7),
  habitBuilder(completions: 25),
  twoWeeksStrong(streak: 14),
  centurion(completions: 100),
  unstoppable(streak: 30);

  new({this.completions = 0, this.streak = 0});

  final int completions;
  final int streak;

  bool isUnlocked(HabitLog log) =>
      log.totalCompletions >= completions && log.streaks().longest >= streak;

  static List<Achievement> unlocked(HabitLog log) => [
    for (final achievement in values)
      if (achievement.isUnlocked(log)) achievement,
  ];
}

/// The level that the user's completions add up to.
final class LevelProgress {
  new of(HabitLog log) : xp = log.totalCompletions * xpPerCompletion;

  static const xpPerCompletion = 10;
  static const xpPerLevel = 500;

  final int xp;

  int get level => xp ~/ xpPerLevel + 1;
  int get xpToNextLevel => xpPerLevel - xp % xpPerLevel;

  /// How far into the level, from 0 to 1.
  double get share => xp % xpPerLevel / xpPerLevel;
}
