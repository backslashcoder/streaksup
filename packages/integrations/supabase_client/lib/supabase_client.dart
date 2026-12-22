/// Supabase setup, and the single place where its errors become failures.
library;

export 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

export 'src/map_to_failure.dart' show mapToFailure;
export 'src/supabase_bootstrap.dart' show SupabaseBootstrap;
export 'src/supabase_config.dart' show SupabaseConfig;
