import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/profile.dart';
import 'package:profile/src/data/repositories/preferences_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync;

void main() {
  late _MockPreferences preferences;
  late PreferencesRepositoryImpl repository;

  setUp(() {
    preferences = _MockPreferences();
    repository = PreferencesRepositoryImpl(preferences);
  });

  test('loads each saved theme', () async {
    for (final theme in ThemePreference.values) {
      when(() => preferences.getString('theme_preference'))
          .thenAnswer((_) async => theme.name);
      expect(await repository.loadThemePreference(), Success(theme));
    }
  });

  test('follows the system when nothing valid is saved', () async {
    for (final saved in [null, 'sepia']) {
      when(() => preferences.getString(any())).thenAnswer((_) async => saved);
      expect(
        await repository.loadThemePreference(),
        const Success(ThemePreference.system),
      );
    }
  });

  test('saves the theme by name', () async {
    when(() => preferences.setString(any(), any())).thenAnswer((_) async {});
    final result = await repository.saveThemePreference(ThemePreference.dark);
    expect(result, isA<Success<void>>());
    verify(() => preferences.setString('theme_preference', 'dark')).called(1);
  });

  test('turns storage errors into failures', () async {
    when(() => preferences.getString(any())).thenThrow(Exception('broken'));
    when(() => preferences.setString(any(), any()))
        .thenThrow(Exception('broken'));
    expect(await repository.loadThemePreference(), isA<Err<ThemePreference>>());
    expect(
      await repository.saveThemePreference(ThemePreference.dark),
      isA<Err<void>>(),
    );
  });
}
