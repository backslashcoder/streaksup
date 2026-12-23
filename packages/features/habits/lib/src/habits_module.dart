import 'package:app_core/app_core.dart';
import 'package:habits/src/data/repositories/demo_habit_repository.dart';
import 'package:habits/src/domain/repositories/habit_repository.dart';
import 'package:habits/src/presentation/cubit/habits_cubit.dart';

/// Builds the habits feature.
final class HabitsModule {
  new demo({required Clock clock})
    : repository = DemoHabitRepository(today: clock.today());

  final HabitRepository repository;

  HabitsCubit createHabitsCubit() => HabitsCubit(repository);
}
