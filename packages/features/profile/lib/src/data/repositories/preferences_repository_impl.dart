import 'package:app_core/app_core.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';
import 'package:profile/src/domain/repositories/preferences_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesRepositoryImpl implements PreferencesRepository {
  const new(this._preferences);

  static const _themeKey = 'theme_preference';

  final SharedPreferencesAsync _preferences;

  @override
  Future<Result<ThemePreference>> loadThemePreference() async {
    try {
      final name = await _preferences.getString(_themeKey);
      // An unknown name can come from a newer version of the app.
      return Success(
        ThemePreference.values.asNameMap()[name] ?? ThemePreference.system,
      );
    } on Object catch (error) {
      return Err(UnexpectedFailure('Could not read the theme: $error'));
    }
  }

  @override
  Future<Result<void>> saveThemePreference(ThemePreference preference) async {
    try {
      await _preferences.setString(_themeKey, preference.name);
      return const Success(null);
    } on Object catch (error) {
      return Err(UnexpectedFailure('Could not save the theme: $error'));
    }
  }
}
