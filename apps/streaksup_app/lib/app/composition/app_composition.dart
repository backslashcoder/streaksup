import 'package:app_core/app_core.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/app_config.dart';
import 'package:supabase_client/supabase_client.dart';

/// Builds every feature module, once, and hands each one what it needs.
///
/// This is the only place that knows how the packages fit together.
final class AppComposition {
  const new({required this.profile});

  static Future<AppComposition> create({
    required AppConfig config,
    required AppLogger logger,
  }) async {
    // The features with remote data receive this client, starting with auth.
    await SupabaseBootstrap.initialize(config.supabase);
    logger.info('Supabase ready at ${config.supabase.url}');
    return AppComposition(profile: await ProfileModule.create(logger: logger));
  }

  final ProfileModule profile;
}
