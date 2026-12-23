import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

void main() {
  // A Wednesday.
  final today = LocalDate(2026, 12, 23);

  Habit habit(
    String id, {
    int startedDaysAgo = 30,
    Set<Weekday> days = Habit.everyDay,
    LocalTimeOfDay? reminder,
    bool isArchived = false,
  }) => Habit(
    id: HabitId(id),
    name: id,
    category: HabitCategory.health,
    icon: HabitIcon.sun,
    tone: HabitTone.violet,
    days: days,
    start: today.addDays(-startedDaysAgo),
    reminder: reminder,
    isArchived: isArchived,
  );

  /// Each habit with how many days ago it was completed.
  HabitLog log(Map<Habit, List<int>> done) => HabitLog(
    today: today,
    habits: [...done.keys],
    completions: {
      for (final MapEntry(:key, :value) in done.entries)
        key.id: {for (final daysAgo in value) today.addDays(-daysAgo)},
    },
  );

  group('canToggle', () {
    final daily = habit('a');

    test('allows today and the six days before', () {
      final state = log({daily: []});
      expect(state.canToggle(daily, today), isTrue);
      expect(state.canToggle(daily, today.addDays(-6)), isTrue);
      expect(state.canToggle(daily, today.addDays(-7)), isFalse);
      expect(state.canToggle(daily, today.addDays(1)), isFalse);
    });

    test('refuses unscheduled days and archived habits', () {
      final monday = habit('m', days: {Weekday.monday});
      final archived = habit('x', isArchived: true);
      final fresh = habit('f', startedDaysAgo: 0);
      final state = log({monday: [], archived: [], fresh: []});
      expect(state.canToggle(monday, today), isFalse);
      expect(state.canToggle(archived, today), isFalse);
      expect(state.canToggle(fresh, today.addDays(-1)), isFalse);
    });
  });

  group('streaks', () {
    test('is zero without habits or completions', () {
      expect(log({}).streaks(), (current: 0, longest: 0));
      expect(log({habit('a'): []}).streaks(), (current: 0, longest: 0));
    });

    test('an unfinished today does not break it', () {
      expect(
        log({
          habit('a'): [1, 2, 3],
        }).streaks(),
        (current: 3, longest: 3),
      );
    });

    test('a missed day breaks it', () {
      expect(
        log({
          habit('a'): [0, 2, 3, 4],
        }).streaks(),
        (current: 1, longest: 3),
      );
    });

    test('a day with nothing planned does not break it', () {
      // Friday 18, Monday 21, Tuesday 22 and Wednesday 23.
      final weekdays = habit('a', days: Habit.weekdays);
      expect(
        log({
          weekdays: [0, 1, 2, 5],
        }).streaks().current,
        4,
      );
    });

    test('any one habit keeps the day', () {
      final a = habit('a');
      final b = habit('b');
      final state = log({
        a: [0, 2],
        b: [1],
      });
      expect(state.streaks().current, 3);
      expect(state.streaks(of: [a]).current, 1);
    });
  });

  test('percentOn weighs every planned completion', () {
    final a = habit('a');
    final b = habit('b', startedDaysAgo: 0);
    final state = log({
      a: [0, 1],
      b: [],
    });
    expect(state.progressOn(today), (done: 1, planned: 2));
    expect(state.percentOn(state.lastDays(2)), 67);
    expect(state.percentOn([today.addDays(-40)]), 0);
  });

  test('archived habits appear only in the past', () {
    final archived = habit('x', isArchived: true);
    final state = log({archived: []});
    expect(state.scheduledOn(today), isEmpty);
    expect(state.scheduledOn(today.addDays(-1)), [archived]);
  });

  test('upcoming reminders are open and sorted by time', () {
    final late = habit('late', reminder: LocalTimeOfDay(21, 0));
    final early = habit('early', reminder: LocalTimeOfDay(7, 0));
    final done = habit('done', reminder: LocalTimeOfDay(6, 0));
    final silent = habit('silent');
    final state = log({
      late: [],
      early: [],
      done: [0],
      silent: [],
    });
    expect(state.upcomingReminders, [early, late]);
  });
}
