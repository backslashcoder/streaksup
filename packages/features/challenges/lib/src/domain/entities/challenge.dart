import 'package:app_core/app_core.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

/// A number of days in a row with at least one completion.
enum Challenge {
  showUp(days: 7),
  mindfulMornings(days: 14, category: HabitCategory.mindfulness),
  everydayEnergy(days: 10, category: HabitCategory.movement),
  turnThePage(days: 21, category: HabitCategory.learning);

  new({required this.days, this.category});

  final int days;

  /// Only habits of this category count. All of them if null.
  final HabitCategory? category;

  /// How it goes for a user who joined on [joined], or never if null.
  ChallengeProgress progress(HabitLog log, {required LocalDate? joined}) {
    if (joined == null) return const ChallengeProgress(0, .open);
    final end = joined.addDays(days - 1);
    final habits = log.habits.where(
      (habit) => category == null || habit.category == category,
    );
    final done = log
        .lastDays(days, end: end)
        .where(
          (date) =>
              date <= log.today && log.progressOn(date, of: habits).done > 0,
        )
        .length;
    return ChallengeProgress(
      done,
      done == days
          ? .completed
          : end < log.today
          ? .expired
          : .active,
    );
  }
}

/// [open] was never joined. [expired] ran out of days and can be retried.
enum ChallengeStatus { open, active, completed, expired }

final class ChallengeProgress {
  const new(this.daysDone, this.status);

  final int daysDone;
  final ChallengeStatus status;
}
