import 'package:app_core/app_core.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/data/repositories/demo_completion_repository.dart';
import 'package:tracking/src/domain/repositories/completion_repository.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';

/// Builds the tracking feature.
final class TrackingModule {
  new demo({required this._habits, required Clock clock})
    : _clock = clock,
      _completions = DemoCompletionRepository(today: clock.today());

  final HabitRepository _habits;
  final CompletionRepository _completions;
  final Clock _clock;

  TrackingCubit createTrackingCubit() =>
      TrackingCubit(habits: _habits, completions: _completions, clock: _clock);
}
