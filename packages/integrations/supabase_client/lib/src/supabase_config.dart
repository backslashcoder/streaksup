/// Where the Supabase project lives and how the app identifies itself to it.
final class SupabaseConfig {
  /// Throws a [FormatException] if either value is missing or malformed.
  factory({required String url, required String publishableKey}) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.isScheme('http') && !uri.isScheme('https')) {
      throw FormatException('SUPABASE_URL must be an http(s) URL', url);
    }
    if (publishableKey.isEmpty) {
      throw const FormatException('SUPABASE_PUBLISHABLE_KEY is missing');
    }
    return SupabaseConfig._(url, publishableKey);
  }

  const new _(this.url, this.publishableKey);

  final String url;

  /// The public client key. Row Level Security protects the data, not this
  /// key. Never put the service role key here.
  final String publishableKey;
}
