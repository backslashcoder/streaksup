import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/habits.dart';
import 'package:tracking/tracking.dart';

final class _MovingClock implements Clock {
  DateTime time = DateTime(2026, 12, 23, 23, 59);

  @override
  DateTime now() => time;

  @override
  LocalDate today() => LocalDate.fromDateTime(time);
}

void main() {
  late _MovingClock clock;
  late HabitsModule habits;
  late TrackingCubit cubit;

  setUp(() async {
    clock = _MovingClock();
    habits = HabitsModule.demo(clock: clock);
    cubit = TrackingModule.demo(
      habits: habits.repository,
      clock: clock,
    ).createTrackingCubit();
    await pumpEventQueue();
  });

  tearDown(() => cubit.close());

  test('the demo data matches the design reference', () {
    final log = cubit.state;
    expect(log.progressOn(log.today), (done: 3, planned: 5));
    expect(log.streaks().current, 13);
    expect(log.totalCompletions, 181);
    expect(log.percentOn(log.lastDays(7)), 71);
  });

  test('toggles a completion and takes it back', () async {
    final journal = cubit.state.habits.last;
    final today = clock.today();
    expect(await cubit.toggle(journal, today), isTrue);
    expect(cubit.state.isDone(journal, today), isTrue);
    expect(await cubit.toggle(journal, today), isFalse);
    expect(cubit.state.isDone(journal, today), isFalse);
  });

  test('does not change days that are closed', () async {
    final habit = cubit.state.habits.first;
    final before = cubit.state;
    expect(await cubit.toggle(habit, clock.today().addDays(-7)), isNull);
    expect(cubit.state, same(before));
  });

  test('follows changes to the habits', () async {
    final habit = cubit.state.habits.first;
    await habits.repository.save(habit.withArchived(isArchived: true));
    expect(cubit.state.active, hasLength(4));
  });

  test('moves on to the next day', () {
    clock.time = clock.time.add(const Duration(minutes: 1));
    cubit.refreshToday();
    expect(cubit.state.today, LocalDate(2026, 12, 24));
    expect(cubit.state.progressOn(cubit.state.today).done, 0);
  });
}
