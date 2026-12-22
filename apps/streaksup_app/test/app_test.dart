import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:streaksup_app/app/app.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/startup_error_app.dart';

final class _SilentLogger implements AppLogger {
  const new();

  @override
  void info(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {}
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final profile = await ProfileModule.create(logger: const _SilentLogger());
    await tester.pumpWidget(
      App(
        key: UniqueKey(),
        composition: AppComposition(profile: profile),
      ),
    );
    await tester.pumpAndSettle();
  }

  AppColors currentColors(WidgetTester tester) =>
      tester.element(find.byType(NavigationBar)).colors;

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
          of: find.byType(NavigationBar),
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
  });

  testWidgets('explains a failed start instead of staying blank', (
    tester,
  ) async {
    await tester.pumpWidget(const StartupErrorApp());
    await tester.pumpAndSettle();
    expect(find.text("StreaksUp couldn't start"), findsOneWidget);
  });
}
