import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on this device whether the user has seen the onboarding.
final class OnboardingStore {
  const new(this._preferences);

  static const _key = 'onboarding_seen';

  final SharedPreferencesAsync _preferences;

  Future<bool> isSeen() async => await _preferences.getBool(_key) ?? false;

  Future<void> markSeen() => _preferences.setBool(_key, true);
}
