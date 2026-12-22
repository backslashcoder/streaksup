import 'package:supabase_client/supabase_client.dart';

/// Build-time settings, passed with `--dart-define-from-file=env/local.json`.
final class AppConfig {
  const new({required this.supabase});

  /// Throws a [FormatException] if a setting is missing or malformed.
  factory fromEnvironment() => AppConfig(
    supabase: SupabaseConfig(
      url: const String.fromEnvironment('SUPABASE_URL'),
      publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    ),
  );

  final SupabaseConfig supabase;
}
