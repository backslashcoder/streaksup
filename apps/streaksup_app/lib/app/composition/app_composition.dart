import 'package:app_core/app_core.dart';
import 'package:challenges/challenges.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/app_config.dart';
import 'package:supabase_client/supabase_client.dart';
import 'package:tracking/tracking.dart';

/// Builds every feature module, once, and hands each one what it needs.
///
/// This is the only place that knows how the packages fit together. The habit
/// data is demo data in memory: Phases 3 to 7 put Supabase behind the same
/// repositories.
final class AppComposition {
  new({required this.clock, required this._profile})
    : _habits = HabitsModule.demo(clock: clock);

  static Future<AppComposition> create({
    required AppConfig config,
    required AppLogger logger,
  }) async {
    // Nothing reads from it before Phase 3.
    await SupabaseBootstrap.initialize(config.supabase);
    logger.info('Supabase ready at ${config.supabase.url}');
    return AppComposition(
      clock: const SystemClock(),
      profile: await ProfileModule.create(logger: logger),
    );
  }

  final Clock clock;
  final ProfileModule _profile;
  final HabitsModule _habits;
  late final TrackingModule _tracking = TrackingModule.demo(
    habits: _habits.repository,
    clock: clock,
  );

  /// Gives [child] the state that several pages share.
  Widget provide({required Widget child}) => RepositoryProvider.value(
    value: clock,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => _profile.createThemeCubit()),
        BlocProvider(create: (_) => ProfileCubit()),
        BlocProvider(create: (_) => _habits.createHabitsCubit()),
        BlocProvider(
          // Created at once, so that the first frame has the habits.
          lazy: false,
          create: (_) => _tracking.createTrackingCubit(),
        ),
        BlocProvider(create: (_) => HabitFilterCubit()),
        BlocProvider(create: (_) => ChartPeriodCubit()),
        BlocProvider(create: (_) => ChallengesCubit(clock: clock)),
      ],
      child: child,
    ),
  );
}
