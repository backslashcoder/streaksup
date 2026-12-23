import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:streaksup_app/app/app.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/bottom_bar.dart';
import 'package:streaksup_app/app/shell/sidebar.dart';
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

  /// Starts the app at [location] in a window of [width] pixels.
  Future<void> pumpApp(
    WidgetTester tester, {
    String location = Routes.overview,
    double width = 1440,
    double height = 1600,
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      App(
        key: UniqueKey(),
        initialLocation: location,
        composition: AppComposition(
          clock: FixedClock(DateTime(2026, 12, 23, 18)),
          profile: await ProfileModule.create(logger: const _SilentLogger()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapLabel(WidgetTester tester, Pattern label) =>
      tap(tester, find.bySemanticsLabel(label).first);

  group('layout', () {
    const pages = [
      Routes.overview,
      Routes.habits,
      '${Routes.habits}/demo-0',
      Routes.calendar,
      Routes.analytics,
      Routes.challenges,
      Routes.achievements,
      Routes.settings,
      '/auth/sign-in',
      '/auth/sign-up',
      '/auth/forgot-password',
      '/auth/reset-password',
    ];
    // An overflow fails the test by itself.
    for (final width in <double>[320, 390, 640, 768, 1024, 1280, 1920]) {
      testWidgets('every page fits $width pixels', (tester) async {
        for (final page in pages) {
          await pumpApp(tester, location: page, width: width);
          expect(tester.takeException(), isNull, reason: page);
        }
      });
    }

    testWidgets('the navigation follows the width', (tester) async {
      await pumpApp(tester, width: 767);
      expect(find.byType(BottomBar), findsOneWidget);
      expect(find.byType(Sidebar), findsNothing);
      await pumpApp(tester, width: 768);
      expect(find.byType(BottomBar), findsNothing);
      expect(tester.getSize(find.byType(Sidebar)).width, 76);
      await pumpApp(tester, width: 1024);
      expect(tester.getSize(find.byType(Sidebar)).width, 210);
      await pumpApp(tester, width: 1280);
      expect(tester.getSize(find.byType(Sidebar)).width, 238);
    });
  });

  testWidgets('screen readers find the navigation and the page', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.semantics.byLabel('Challenges'), findsOne);
    expect(find.semantics.byLabel('Good evening, Alex.'), findsOne);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('the sidebar opens every page', (tester) async {
    await pumpApp(tester);
    for (final (label, title) in [
      ('My Habits', 'Your routines'),
      ('Calendar', 'Habit calendar'),
      ('Analytics', 'Weekly trend'),
      ('Achievements', 'Recent milestones'),
      ('Settings', 'Your profile'),
      ('Overview', 'Today’s habits'),
    ]) {
      await tap(
        tester,
        find
            .descendant(of: find.byType(Sidebar), matching: find.text(label))
            .first,
      );
      expect(find.text(title), findsOneWidget, reason: label);
    }
  });

  testWidgets('completing a habit updates the progress', (tester) async {
    await pumpApp(tester);
    expect(find.text('60%'), findsOneWidget);
    await tapLabel(tester, 'Complete Evening journal');
    expect(find.text('80%'), findsOneWidget);
    await tapLabel(tester, 'Undo Evening journal');
    expect(find.text('60%'), findsOneWidget);
    await tester.pump(ToastHost.duration);
  });

  testWidgets('creates, edits and archives a habit', (tester) async {
    await pumpApp(tester, location: Routes.habits);
    await tap(tester, find.text('New habit'));
    await tester.enterText(find.byType(TextField).at(1), 'Stretch');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save habit'));
    expect(find.text('Create a habit'), findsNothing);

    await tap(tester, find.text('Stretch'));
    await tap(tester, find.text('Edit habit'));
    await tester.enterText(find.byType(TextField).first, 'Yoga');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save habit'));
    expect(find.text('Yoga'), findsWidgets);

    await tap(tester, find.text('Archive habit'));
    await tester.pump(ToastHost.duration);
    await tap(
      tester,
      find.descendant(
        of: find.byType(Sidebar),
        matching: find.text('My Habits'),
      ),
    );
    expect(find.text('Yoga'), findsNothing);
    await tap(tester, find.text('Archived'));
    expect(find.text('Yoga'), findsOneWidget);
  });

  testWidgets('searches the habits', (tester) async {
    await pumpApp(tester, location: Routes.habits);
    await tester.enterText(find.byType(TextField), 'read');
    await tester.pumpAndSettle();
    expect(find.text('Read 10 pages'), findsOneWidget);
    expect(find.text('Morning meditation'), findsNothing);
  });

  testWidgets('escape closes the reminders', (tester) async {
    await pumpApp(tester);
    await tapLabel(tester, 'Upcoming reminders');
    expect(find.text('Reminders'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Reminders'), findsNothing);
  });

  testWidgets('the dark theme survives a restart', (tester) async {
    await pumpApp(tester, location: Routes.settings);
    await tapLabel(tester, RegExp('Light'));
    await tap(tester, find.widgetWithText(MenuItemButton, 'Dark'));
    await pumpApp(tester);
    expect(
      tester.element(find.byType(Sidebar)).colors.paper,
      AppColors.dark.paper,
    );
  });

  testWidgets('an unknown address leads back to the overview', (tester) async {
    await pumpApp(tester, location: '/nope');
    expect(find.byType(Sidebar), findsNothing);
    await tap(tester, find.byType(PrimaryButton));
    expect(find.text('Today’s habits'), findsOneWidget);
  });

  testWidgets('a failed start shows a message', (tester) async {
    await tester.pumpWidget(const StartupErrorApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Text), findsWidgets);
  });
}
