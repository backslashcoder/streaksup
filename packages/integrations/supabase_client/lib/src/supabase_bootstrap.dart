import 'package:supabase_client/src/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseBootstrap {
  /// Sets up Supabase and restores the saved session from the device. Does
  /// not wait for the network. Call this once, at startup.
  static Future<SupabaseClient> initialize(SupabaseConfig config) async {
    final supabase = await Supabase.initialize(
      url: config.url,
      publishableKey: config.publishableKey,
    );
    return supabase.client;
  }
}
