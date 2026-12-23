import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    home: ToastHost(
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

void main() {
  group('AppText', () {
    testWidgets('is as tall as in a browser', (tester) async {
      await _pump(
        tester,
        AppText('Title', style: AppTypography.display(39, height: 1.25)),
      );
      expect(tester.getSize(find.byType(AppText)).height, 48.75);
    });

    testWidgets('lets a long word stick out instead of breaking it', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 60,
          child: AppText(
            'Total completions',
            style: AppTypography.body.copyWith(height: 1.25),
          ),
        ),
      );
      final size = tester.getSize(find.byType(AppText));
      expect(size, const Size(60, 35), reason: 'two lines');
    });

    testWidgets('can be a heading', (tester) async {
      await _pump(
        tester,
        AppText('Title', style: AppTypography.heading, isHeader: true),
      );
      expect(
        tester.getSemantics(find.text('Title')),
        isSemantics(label: 'Title', isHeader: true),
      );
    });
  });

  group('PrimaryButton', () {
    testWidgets('works with the pointer and the keyboard', (tester) async {
      var taps = 0;
      await _pump(tester, PrimaryButton(label: 'Save', onTap: () => taps++));
      await tester.tap(find.text('Save'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 2);
      expect(tester.getSize(find.byType(PrimaryButton)).height, 44);
    });

    testWidgets('is disabled without a callback', (tester) async {
      await _pump(tester, const PrimaryButton(label: 'Save', onTap: null));
      expect(
        tester.getSemantics(find.text('Save')),
        isSemantics(
          label: 'Save',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    });
  });

  testWidgets('AppSelect opens a menu and reports the choice', (tester) async {
    String? choice;
    await _pump(
      tester,
      IntrinsicWidth(
        child: AppSelect(
          values: const ['One', 'Two'],
          value: 'One',
          labelOf: (value) => value,
          onChanged: (value) => choice = value,
          label: 'Number',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Number, One'), findsOneWidget);
    await tester.tap(find.byType(AppSelect<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Two'));
    await tester.pumpAndSettle();
    expect(choice, 'Two');
  });

  testWidgets('AppTextField is 44 pixels high and reports its text', (
    tester,
  ) async {
    var text = '';
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await _pump(
      tester,
      AppTextField(controller: controller, onChanged: (value) => text = value),
    );
    await tester.enterText(find.byType(TextField), 'Read');
    expect(text, 'Read');
    expect(tester.getSize(find.byType(AppTextField)).height, 44);
  });

  testWidgets('a toast replaces the one before and goes away', (tester) async {
    await _pump(tester, const Text('page'));
    final context = tester.element(find.text('page'));
    showToast(context, 'first');
    showToast(context, 'second');
    await tester.pump();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
    await tester.pump(ToastHost.duration);
    expect(find.text('second'), findsNothing);
  });

  testWidgets('every icon can be drawn', (tester) async {
    // A malformed path throws while painting.
    await _pump(
      tester,
      Wrap(children: [for (final icon in AppIcons.values) AppIcon(icon)]),
    );
    expect(find.byType(AppIcon), findsNWidgets(AppIcons.values.length));
  });
}
