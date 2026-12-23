import 'package:achievements/achievements.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

void main() {
  final today = LocalDate(2026, 12, 23);

  /// A log of one habit that was completed on the last [count] days.
  HabitLog log(int count) => HabitLog(
    today: today,
    habits: [
      Habit(
        id: const HabitId('a'),
        name: 'a',
        category: HabitCategory.health,
        icon: HabitIcon.sun,
        tone: HabitTone.violet,
        days: Habit.everyDay,
        start: today.addDays(-200),
      ),
    ],
    completions: {
      const HabitId('a'): {for (var i = 0; i < count; i++) today.addDays(-i)},
    },
  );

  test('achievements unlock at their threshold', () {
    expect(Achievement.unlocked(log(0)), isEmpty);
    expect(Achievement.unlocked(log(1)), [Achievement.firstStep]);
    expect(Achievement.onARoll.isUnlocked(log(6)), isFalse);
    expect(Achievement.onARoll.isUnlocked(log(7)), isTrue);
    expect(Achievement.unlocked(log(100)), Achievement.values);
  });

  test('levels take 500 XP each', () {
    final start = LevelProgress.of(log(0));
    expect((start.level, start.xpToNextLevel, start.share), (1, 500, 0));
    final almost = LevelProgress.of(log(49));
    expect((almost.level, almost.xpToNextLevel), (1, 10));
    final next = LevelProgress.of(log(75));
    expect((next.level, next.xp, next.share), (2, 750, .5));
  });
}
