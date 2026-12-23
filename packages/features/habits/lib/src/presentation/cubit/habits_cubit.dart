import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/src/domain/entities/habit.dart';
import 'package:habits/src/domain/repositories/habit_repository.dart';

/// The user's habits, archived ones too, and the changes to them.
class HabitsCubit extends Cubit<List<Habit>> {
  new(this._repository) : super(const []) {
    _subscription = _repository.watch().listen(emit);
  }

  final HabitRepository _repository;
  late final StreamSubscription<List<Habit>> _subscription;

  /// Returns whether it worked. A failure goes to [addError].
  Future<bool> save(Habit habit) async {
    switch (await _repository.save(habit)) {
      case Success():
        return true;
      case Err(:final failure):
        if (!isClosed) addError(failure);
        return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
