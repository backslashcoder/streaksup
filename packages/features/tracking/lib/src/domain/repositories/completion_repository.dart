import 'package:app_core/app_core.dart';
import 'package:habits/habits.dart';

abstract interface class CompletionRepository {
  /// The completed days of every habit: now, and again after every change.
  Stream<Map<HabitId, Set<LocalDate>>> watch();

  Future<Result<void>> setCompleted(
    HabitId habit,
    LocalDate date, {
    required bool isCompleted,
  });
}
