import 'package:app_core/app_core.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:profile/profile.dart';
import 'package:profile/src/domain/repositories/preferences_repository.dart';

class _MockRepository extends Mock implements PreferencesRepository;

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(ThemePreference.system));

  setUp(() {
    repository = _MockRepository();
    when(() => repository.saveThemePreference(any()))
        .thenAnswer((_) async => const Success(null));
  });

  ThemeCubit build() =>
      ThemeCubit(initial: ThemePreference.system, repository: repository);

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
    act: (cubit) => cubit.select(ThemePreference.system),
    expect: () => <ThemePreference>[],
    verify: (_) => verifyNever(() => repository.saveThemePreference(any())),
  );

  blocTest<ThemeCubit, ThemePreference>(
    'keeps the choice and reports the failure when saving fails',
    setUp: () =>
        when(() => repository.saveThemePreference(any()))
            .thenAnswer((_) async => const Err(UnexpectedFailure('disk full'))),
    build: build,
    act: (cubit) => cubit.select(ThemePreference.light),
    expect: () => [ThemePreference.light],
    errors: () => [isA<UnexpectedFailure>()],
  );

  testWidgets('tapping an option selects it', (tester) async {
    final cubit = build();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: ProfileLocalizations.localizationsDelegates,
        supportedLocales: ProfileLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: ThemePreferenceSelector()),
        ),
      ),
    );
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(cubit.state, ThemePreference.dark);
  });
}
