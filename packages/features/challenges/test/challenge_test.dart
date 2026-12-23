import 'package:app_core/app_core.dart';
import 'package:challenges/challenges.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

void main() {
  final today = LocalDate(2026, 12, 23);

  HabitLog log(HabitCategory category, Iterable<int> doneDaysAgo) => HabitLog(
    today: today,
    habits: [
      Habit(
        id: const HabitId('a'),
        name: 'a',
        category: category,
        icon: HabitIcon.sun,
        tone: HabitTone.violet,
        days: Habit.everyDay,
        start: today.addDays(-60),
      ),
    ],
    completions: {
      const HabitId('a'): {
        for (final daysAgo in doneDaysAgo) today.addDays(-daysAgo),
      },
    },
  );

  (int, ChallengeStatus) progress(
    Challenge challenge,
    HabitLog log, {
    int? joinedDaysAgo,
  }) {
    final result = challenge.progress(
      log,
      joined: joinedDaysAgo == null ? null : today.addDays(-joinedDaysAgo),
    );
    return (result.daysDone, result.status);
  }

  test('is open until joined', () {
    expect(progress(.showUp, log(.health, [0, 1])), (0, ChallengeStatus.open));
  });

  test('counts only the days since joining', () {
    expect(progress(.showUp, log(.health, [0, 1, 2, 3]), joinedDaysAgo: 1), (
      2,
      ChallengeStatus.active,
    ));
  });

  test('is completed when every day counts', () {
    final all = log(.health, [for (var i = 0; i < 7; i++) i]);
    expect(progress(.showUp, all, joinedDaysAgo: 6), (
      7,
      ChallengeStatus.completed,
    ));
  });

  test('expires when a day was missed and the time is up', () {
    expect(progress(.showUp, log(.health, [7, 6]), joinedDaysAgo: 7), (
      2,
      ChallengeStatus.expired,
    ));
  });

  test('a category challenge ignores other habits', () {
    expect(progress(.turnThePage, log(.health, [0]), joinedDaysAgo: 0), (
      0,
      ChallengeStatus.active,
    ));
    expect(progress(.turnThePage, log(.learning, [0]), joinedDaysAgo: 0), (
      1,
      ChallengeStatus.active,
    ));
  });

  test('joining starts today and shows the active tab', () async {
    final cubit = ChallengesCubit(clock: FixedClock(DateTime(2026, 12, 23)));
    addTearDown(cubit.close);
    cubit
      ..showTab(ChallengeTab.discover)
      ..join(Challenge.turnThePage);
    expect(cubit.state.tab, ChallengeTab.active);
    expect(cubit.state.joined[Challenge.turnThePage], today);
    expect(cubit.state.joined, contains(Challenge.showUp));
  });
}
