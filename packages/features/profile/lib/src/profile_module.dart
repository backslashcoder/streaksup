import 'package:app_core/app_core.dart';
import 'package:profile/src/data/repositories/preferences_repository_impl.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';
import 'package:profile/src/domain/repositories/preferences_repository.dart';
import 'package:profile/src/presentation/cubit/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds the profile feature.
final class ProfileModule {
  new _(this._preferences, this._initialTheme);

  /// Loads the saved theme first, so the first frame already uses it.
  static Future<ProfileModule> create({required AppLogger logger}) async {
    final preferences = PreferencesRepositoryImpl(SharedPreferencesAsync());
    final theme = switch (await preferences.loadThemePreference()) {
      Success(:final value) => value,
      Err(:final failure) => _fallBack(logger, failure),
    };
    return ProfileModule._(preferences, theme);
  }

  static ThemePreference _fallBack(AppLogger logger, Failure failure) {
    logger.error('Using the system theme', error: failure);
    return ThemePreference.system;
  }

  final PreferencesRepository _preferences;
  final ThemePreference _initialTheme;

  ThemeCubit createThemeCubit() =>
      ThemeCubit(initial: _initialTheme, repository: _preferences);
}
