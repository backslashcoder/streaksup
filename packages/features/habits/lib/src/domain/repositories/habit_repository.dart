import 'package:app_core/app_core.dart';
import 'package:habits/src/domain/entities/habit.dart';

abstract interface class HabitRepository {
  /// All habits, archived ones too: now, and again after every change.
  Stream<List<Habit>> watch();

  /// Adds [habit], or replaces the one with the same id.
  Future<Result<void>> save(Habit habit);
}
