import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_client/supabase_client.dart';

void main() {
  test('accepts an http or https URL with a key', () {
    for (final url in ['http://10.0.2.2:54321', 'https://x.supabase.co']) {
      final config = SupabaseConfig(url: url, publishableKey: 'key');
      expect(config.url, url);
      expect(config.publishableKey, 'key');
    }
  });

  test('rejects missing or malformed values', () {
    for (final (url, key) in [
      ('', 'key'),
      ('x.supabase.co', 'key'),
      ('ftp://x.supabase.co', 'key'),
      ('https://x.supabase.co', ''),
    ]) {
      expect(
        () => SupabaseConfig(url: url, publishableKey: key),
        throwsFormatException,
        reason: '"$url" / "$key"',
      );
    }
  });
}
