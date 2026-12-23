import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:habits/src/domain/entities/habit.dart';
import 'package:habits/src/domain/repositories/habit_repository.dart';

/// Demo habits, kept in memory until the page reloads. The Supabase
/// repository replaces this in Phase 4.
final class DemoHabitRepository implements HabitRepository {
  new({required LocalDate today}) : _habits = _seed(today);

  List<Habit> _habits;
  final _changes = StreamController<List<Habit>>.broadcast(sync: true);

  @override
  Stream<List<Habit>> watch() => Stream.multi((controller) {
    controller.add(_habits);
    final subscription = _changes.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<Result<void>> save(Habit habit) async {
    final exists = _habits.any((other) => other.id == habit.id);
    _habits = List.unmodifiable([
      for (final other in _habits)
        if (other.id == habit.id) habit else other,
      if (!exists) habit,
    ]);
    _changes.add(_habits);
    return const Success(null);
  }

  static List<Habit> _seed(LocalDate today) {
    Habit habit(
      int index,
      String name,
      HabitCategory category,
      HabitIcon icon,
      HabitTone tone,
      LocalTimeOfDay reminder,
    ) => Habit(
      id: HabitId('demo-$index'),
      name: name,
      description: 'Make a little time for what matters.',
      category: category,
      icon: icon,
      tone: tone,
      days: Habit.everyDay,
      start: today.addDays(-55),
      reminder: reminder,
    );
    return List.unmodifiable([
      habit(0, 'Morning meditation', .mindfulness, .sun, .violet, .new(7, 0)),
      habit(1, 'Read 10 pages', .learning, .book, .mint, .new(8, 30)),
      habit(2, 'Drink 8 glasses of water', .health, .drop, .blue, .new(14, 0)),
      habit(
        3,
        'Go for a 30-minute walk',
        .movement,
        .walk,
        .coral,
        .new(17, 30),
      ),
      habit(4, 'Evening journal', .personal, .moon, .gold, .new(21, 0)),
    ]);
  }
}
