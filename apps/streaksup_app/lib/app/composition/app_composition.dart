import 'package:app_core/app_core.dart';
import 'package:profile/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaksup_app/app/app_config.dart';
import 'package:streaksup_app/app/launch/launch_controller.dart';
import 'package:streaksup_app/app/launch/onboarding_store.dart';
import 'package:supabase_client/supabase_client.dart';

/// Builds every feature module, once, and hands each one what it needs.
///
/// This is the only place that knows how the packages fit together.
final class AppComposition {
  const new({
    required this.profile,
    required this._onboarding,
    required this._logger,
  });

  static Future<AppComposition> create({
    required AppConfig config,
    required AppLogger logger,
  }) async {
    // The features with remote data receive this client, starting with auth.
    await SupabaseBootstrap.initialize(config.supabase);
    logger.info('Supabase ready at ${config.supabase.url}');
    return AppComposition(
      profile: await ProfileModule.create(logger: logger),
      onboarding: OnboardingStore(SharedPreferencesAsync()),
      logger: logger,
    );
  }

  final ProfileModule profile;
  final OnboardingStore _onboarding;
  final AppLogger _logger;

  LaunchController createLaunchController() =>
      LaunchController(onboarding: _onboarding, logger: _logger);
}
