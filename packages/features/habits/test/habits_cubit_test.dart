import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/habits.dart';

final class _FailingRepository implements HabitRepository {
  @override
  Stream<List<Habit>> watch() => const Stream.empty();

  @override
  Future<Result<void>> save(Habit habit) async =>
      const Err(UnexpectedFailure('offline'));
}

final class _RecordingCubit extends HabitsCubit {
  new(super._repository);

  final errors = <Object>[];

  @override
  void onError(Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(error, stackTrace);
  }
}

void main() {
  final today = LocalDate(2026, 12, 23);
  final clock = FixedClock(DateTime(2026, 12, 23, 18));

  Habit habit(HabitId id, {String name = 'Stretch'}) => Habit(
    id: id,
    name: name,
    category: HabitCategory.health,
    icon: HabitIcon.spark,
    tone: HabitTone.mint,
    days: Habit.weekdays,
    start: today,
  );

  test('starts with the habits of the repository', () async {
    final cubit = HabitsModule.demo(clock: clock).createHabitsCubit();
    addTearDown(cubit.close);
    await pumpEventQueue();
    expect(cubit.state, hasLength(5));
  });

  test('adds a new habit and replaces a saved one', () async {
    final cubit = HabitsModule.demo(clock: clock).createHabitsCubit();
    addTearDown(cubit.close);
    await pumpEventQueue();
    final id = HabitId.generate();

    expect(await cubit.save(habit(id)), isTrue);
    expect(cubit.state.last.name, 'Stretch');

    await cubit.save(habit(id, name: 'Yoga').withArchived(isArchived: true));
    expect(cubit.state, hasLength(6));
    expect(cubit.state.last.name, 'Yoga');
    expect(cubit.state.last.isArchived, isTrue);
  });

  test('reports a failed save', () async {
    final cubit = _RecordingCubit(_FailingRepository());
    addTearDown(cubit.close);
    expect(await cubit.save(habit(HabitId.generate())), isFalse);
    expect(cubit.errors, [isA<UnexpectedFailure>()]);
  });

  test('a habit is scheduled on its days from its start', () {
    final weekday = habit(const HabitId('a'));
    expect(weekday.isScheduledOn(today), isTrue);
    expect(weekday.isScheduledOn(today.addDays(-1)), isFalse);
    expect(weekday.isScheduledOn(LocalDate(2026, 12, 26)), isFalse);
  });

  test('generated ids are version 4 UUIDs', () {
    final pattern = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    final ids = {for (var i = 0; i < 100; i++) HabitId.generate().value};
    expect(ids, hasLength(100));
    expect(ids, everyElement(matches(pattern)));
  });
}
