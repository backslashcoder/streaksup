import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:habits/habits.dart';
import 'package:meta/meta.dart';

/// How many of the planned habits were done.
typedef DayProgress = ({int done, int planned});

typedef Streaks = ({int current, int longest});

/// The habits together with the days each was completed, and every figure
/// worked out from them.
@immutable
final class HabitLog {
  const new({
    required this.today,
    required this.habits,
    required this.completions,
  });

  /// Completions can be changed today and on the six days before.
  static const editableDays = 7;

  final LocalDate today;

  /// All habits, archived ones too. Their completions still count.
  final List<Habit> habits;

  final Map<HabitId, Set<LocalDate>> completions;

  List<Habit> get active => [
    for (final habit in habits)
      if (!habit.isArchived) habit,
  ];

  int get totalCompletions =>
      completions.values.fold(0, (total, dates) => total + dates.length);

  Habit? find(HabitId id) =>
      habits.where((habit) => habit.id == id).firstOrNull;

  bool isDone(Habit habit, LocalDate date) =>
      completions[habit.id]?.contains(date) ?? false;

  /// Whether the user may change the completion of [habit] on [date].
  bool canToggle(Habit habit, LocalDate date) =>
      !habit.isArchived &&
      habit.isScheduledOn(date) &&
      date <= today &&
      date.daysUntil(today) < editableDays;

  /// What to show for [date]. Archived habits only appear in the past.
  List<Habit> scheduledOn(LocalDate date, {Iterable<Habit>? of}) => [
    for (final habit in of ?? habits)
      if (habit.isScheduledOn(date) && (!habit.isArchived || date < today))
        habit,
  ];

  /// Today's habits that have a reminder and are not done, earliest first.
  List<Habit> get upcomingReminders => [
    for (final habit in scheduledOn(today))
      if (habit.reminder != null && !isDone(habit, today)) habit,
  ]..sort((a, b) => a.reminder!.compareTo(b.reminder!));

  DayProgress progressOn(LocalDate date, {Iterable<Habit>? of}) {
    var done = 0;
    var planned = 0;
    for (final habit in of ?? habits) {
      if (!habit.isScheduledOn(date)) continue;
      planned++;
      if (isDone(habit, date)) done++;
    }
    return (done: done, planned: planned);
  }

  /// The share of planned completions that happened on [days], in percent.
  int percentOn(Iterable<LocalDate> days, {Iterable<Habit>? of}) {
    var done = 0;
    var planned = 0;
    for (final day in days) {
      final progress = progressOn(day, of: of);
      done += progress.done;
      planned += progress.planned;
    }
    return planned == 0 ? 0 : (done * 100 / planned).round();
  }

  /// Days in a row with at least one completion. A day with nothing planned
  /// does not break a streak, and neither does today while it is unfinished.
  Streaks streaks({Iterable<Habit>? of}) {
    final selected = of ?? habits;
    if (selected.isEmpty) return (current: 0, longest: 0);
    var current = 0;
    var longest = 0;
    final first = selected
        .map((habit) => habit.start)
        .reduce((a, b) => a < b ? a : b);
    for (var date = first; date <= today; date = date.addDays(1)) {
      final progress = progressOn(date, of: selected);
      if (progress.done > 0) {
        longest = max(longest, ++current);
      } else if (progress.planned > 0 && date != today) {
        current = 0;
      }
    }
    return (current: current, longest: longest);
  }

  /// The [count] days that end with [end], or with today.
  List<LocalDate> lastDays(int count, {LocalDate? end}) => [
    for (var i = count - 1; i >= 0; i--) (end ?? today).addDays(-i),
  ];
}
