import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/domain/entities/habit_log.dart';
import 'package:tracking/src/domain/repositories/completion_repository.dart';

/// The [HabitLog] that every screen reads.
class TrackingCubit extends Cubit<HabitLog> {
  new({
    required HabitRepository habits,
    required CompletionRepository completions,
    required Clock clock,
  }) : _completions = completions,
       _clock = clock,
       super(
         HabitLog(
           today: clock.today(),
           habits: const [],
           completions: const {},
         ),
       ) {
    _subscriptions = [
      habits.watch().listen((habits) => _update(habits: habits)),
      completions.watch().listen(
        (completions) => _update(completions: completions),
      ),
    ];
  }

  final CompletionRepository _completions;
  final Clock _clock;
  late final List<StreamSubscription<void>> _subscriptions;

  void _update({
    List<Habit>? habits,
    Map<HabitId, Set<LocalDate>>? completions,
  }) => emit(
    HabitLog(
      today: _clock.today(),
      habits: habits ?? state.habits,
      completions: completions ?? state.completions,
    ),
  );

  /// Call when the app comes back into view: the day may have changed.
  void refreshToday() {
    if (state.today != _clock.today()) _update();
  }

  /// Completes [habit] on [date], or takes that back.
  ///
  /// Returns whether it is done now, or null if nothing changed.
  Future<bool?> toggle(Habit habit, LocalDate date) async {
    if (!state.canToggle(habit, date)) return null;
    final isCompleted = !state.isDone(habit, date);
    final result = await _completions.setCompleted(
      habit.id,
      date,
      isCompleted: isCompleted,
    );
    switch (result) {
      case Success():
        return isCompleted;
      case Err(:final failure):
        if (!isClosed) addError(failure);
        return null;
    }
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await super.close();
  }
}
