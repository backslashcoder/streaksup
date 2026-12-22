import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:streaksup_app/app/app.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/launch/launch_controller.dart';
import 'package:streaksup_app/app/launch/onboarding_store.dart';
import 'package:streaksup_app/app/shell/splash_page.dart';
import 'package:streaksup_app/app/startup_error_app.dart';

final class _SilentLogger implements AppLogger {
  const new();

  @override
  void info(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

void main() {
  late OnboardingStore onboarding;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    onboarding = OnboardingStore(SharedPreferencesAsync());
  });

  Future<void> startApp(WidgetTester tester) async {
    const logger = _SilentLogger();
    await tester.pumpWidget(
      App(
        key: UniqueKey(),
        composition: AppComposition(
          profile: await ProfileModule.create(logger: logger),
          onboarding: onboarding,
          logger: logger,
        ),
      ),
    );
  }

  Future<void> passSplash(WidgetTester tester) async {
    await tester.pump(LaunchController.minimumSplash);
    await tester.pumpAndSettle();
  }

  /// Starts the app as a user who has seen the onboarding.
  Future<void> pumpApp(WidgetTester tester) async {
    await onboarding.markSeen();
    await startApp(tester);
    await passSplash(tester);
  }

  AppColors currentColors(WidgetTester tester) =>
      tester.element(find.byType(AppBottomNavigation)).colors;

  testWidgets('goes from the splash through the onboarding to Today, once', (
    tester,
  ) async {
    await startApp(tester);
    await tester.pump();
    expect(find.byType(SplashPage), findsOneWidget);

    await passSplash(tester);
    expect(find.text('Small habits. Bigger days.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Streaks that respect your schedule.'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Watch consistency add up.'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('This screen arrives in phase 5.'), findsOneWidget);

    await startApp(tester);
    await passSplash(tester);
    expect(find.text('This screen arrives in phase 5.'), findsOneWidget);
  });

  testWidgets('the onboarding can be skipped', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNavigation), findsOneWidget);
    expect(await onboarding.isSeen(), isTrue);
  });

  testWidgets('back returns to the previous onboarding page', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Small habits. Bigger days.'), findsOneWidget);
  });

  testWidgets('the onboarding fits a small phone with large text and '
      'reduced motion', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 568);
    tester.platformDispatcher
      ..textScaleFactorTestValue = 2
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await startApp(tester);
    await passSplash(tester);
    for (final label in ['Next', 'Next', 'Get started']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.byType(AppBottomNavigation), findsOneWidget);
  });

  testWidgets('opens the component gallery from Profile', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Component gallery'));
    // The gallery contains a loading state, which never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Buttons'), findsOneWidget);
    for (var i = 0; i < 40; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Typography'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('starts on Today and opens every tab', (tester) async {
    await pumpApp(tester);
    expect(find.text('This screen arrives in phase 5.'), findsOneWidget);

    for (final (tab, phase) in [
      ('Habits', 4),
      ('Insights', 6),
      ('Profile', 6),
      ('Today', 5),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(AppBottomNavigation),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
      // Once as the tab label and once as the page title.
      expect(find.text(tab), findsNWidgets(2));
      expect(find.text('This screen arrives in phase $phase.'), findsOneWidget);
    }
  });

  testWidgets('switches the theme and keeps it after a restart', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(currentColors(tester), AppColors.light);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(currentColors(tester), AppColors.dark);

    await pumpApp(tester);
    expect(currentColors(tester), AppColors.dark);
  });

  testWidgets('follows the device theme by default', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);
    expect(currentColors(tester), AppColors.dark);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('explains a failed start instead of staying blank', (
    tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());
    await tester.pumpAndSettle();
    expect(find.text("StreaksUp couldn't start"), findsOneWidget);
  });
}
