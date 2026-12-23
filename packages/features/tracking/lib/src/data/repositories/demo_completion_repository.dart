import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/domain/repositories/completion_repository.dart';

/// Eight weeks of demo completions, kept in memory until the page reloads.
/// The Supabase repository replaces this in Phase 5.
final class DemoCompletionRepository implements CompletionRepository {
  new({required LocalDate today})
    : _completions = {
        for (var habit = 0; habit < 5; habit++)
          HabitId('demo-$habit'): {
            for (var daysAgo = 0; daysAgo < 56; daysAgo++)
              if (_wasDone(habit, daysAgo)) today.addDays(-daysAgo),
          },
      };

  Map<HabitId, Set<LocalDate>> _completions;
  final _changes = StreamController<Map<HabitId, Set<LocalDate>>>.broadcast(
    sync: true,
  );

  @override
  Stream<Map<HabitId, Set<LocalDate>>> watch() => Stream.multi((controller) {
    controller.add(_completions);
    final subscription = _changes.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<Result<void>> setCompleted(
    HabitId habit,
    LocalDate date, {
    required bool isCompleted,
  }) async {
    final dates = _completions[habit] ?? const {};
    _completions = {
      ..._completions,
      habit: isCompleted ? {...dates, date} : dates.difference({date}),
    };
    _changes.add(_completions);
    return const Success(null);
  }

  /// The pattern of the design reference.
  static bool _wasDone(int habit, int daysAgo) => switch (daysAgo) {
    0 => habit < 3,
    <= 12 => habit < const [4, 3, 5, 4, 2, 4, 5][(daysAgo - 1) % 7],
    13 => false,
    _ => (daysAgo * 3 + habit * 7) % 11 < 7,
  };
}
