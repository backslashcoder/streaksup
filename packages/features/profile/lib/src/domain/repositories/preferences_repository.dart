import 'package:app_core/app_core.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';

/// Preferences that belong to this device, not to the account.
abstract interface class PreferencesRepository {
  /// Succeeds with [ThemePreference.system] if the user never chose a theme.
  Future<Result<ThemePreference>> loadThemePreference();

  Future<Result<void>> saveThemePreference(ThemePreference preference);
}
