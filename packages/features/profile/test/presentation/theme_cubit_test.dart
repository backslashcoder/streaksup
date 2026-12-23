import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/profile.dart';
import 'package:profile/src/domain/repositories/preferences_repository.dart';

class _MockRepository extends Mock implements PreferencesRepository;

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(ThemePreference.light));

  setUp(() {
    repository = _MockRepository();
    when(() => repository.saveThemePreference(any()))
        .thenAnswer((_) async => const Success(null));
  });

  ThemeCubit build() =>
      ThemeCubit(initial: ThemePreference.light, repository: repository);

  blocTest<ThemeCubit, ThemePreference>(
    'applies and saves a new choice',
    build: build,
    act: (cubit) => cubit.select(ThemePreference.dark),
    expect: () => [ThemePreference.dark],
    verify: (_) =>
        verify(() => repository.saveThemePreference(ThemePreference.dark))
            .called(1),
  );

  blocTest<ThemeCubit, ThemePreference>(
    'ignores the current choice',
    build: build,
    act: (cubit) => cubit.select(ThemePreference.light),
    expect: () => <ThemePreference>[],
    verify: (_) => verifyNever(() => repository.saveThemePreference(any())),
  );

  blocTest<ThemeCubit, ThemePreference>(
    'keeps the choice and reports the failure when saving fails',
    setUp: () =>
        when(() => repository.saveThemePreference(any()))
            .thenAnswer((_) async => const Err(UnexpectedFailure('disk full'))),
    build: build,
    act: (cubit) => cubit.select(ThemePreference.dark),
    expect: () => [ThemePreference.dark],
    errors: () => [isA<UnexpectedFailure>()],
  );
}
