import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void main() {
  group('PrimaryButton', () {
    testWidgets('ignores presses while loading but keeps its name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var presses = 0;
      Widget button({required bool loading}) => PrimaryButton(
        label: 'Save',
        loading: loading,
        onPressed: () => presses++,
      );
      await pumpComponent(tester, button(loading: false));
      await tester.tap(find.byType(PrimaryButton));
      expect(presses, 1);
      final size = tester.getSize(find.byType(PrimaryButton));

      await pumpComponent(tester, button(loading: true));
      await tester.tap(find.byType(PrimaryButton));
      expect(presses, 1);
      expect(tester.getSize(find.byType(PrimaryButton)), size);
      expect(find.bySemanticsLabel('Save'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('can be pressed from a keyboard', (tester) async {
      var presses = 0;
      await pumpComponent(
        tester,
        PrimaryButton(label: 'Save', onPressed: () => presses++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(presses, 1);
    });
  });

  testWidgets('interactive components meet the accessibility guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final dark in [false, true]) {
      await pumpComponent(
        tester,
        dark: dark,
        Column(
          spacing: 8,
          children: [
            PrimaryButton(label: 'Save', onPressed: () {}),
            AppTextButton(label: 'Skip', onPressed: () {}),
            AppIconButton(icon: AppIcons.add, label: 'Add', onPressed: () {}),
            HabitTile(
              title: 'Read',
              icon: HabitIcon.read,
              color: HabitColor.indigo,
              streak: 5,
              streakLabel: '5 day streak',
              onToggle: (_) {},
              onTap: () {},
            ),
            ColorSwatchPicker(
              selected: HabitColor.teal,
              onChanged: (_) {},
              semanticLabelOf: (color) => color.name,
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantics.dispose();
  });

  testWidgets('AppPasswordField shows and hides the text', (tester) async {
    await pumpComponent(
      tester,
      const AppPasswordField(
        label: 'Password',
        showLabel: 'Show password',
        hideLabel: 'Hide password',
      ),
    );
    bool obscured() =>
        tester.widget<EditableText>(find.byType(EditableText)).obscureText;
    expect(obscured(), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(obscured(), isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(obscured(), isTrue);
  });

  group('HabitTile', () {
    testWidgets('the check completes it and the rest opens it', (tester) async {
      final toggles = <bool>[];
      var opened = 0;
      await pumpComponent(
        tester,
        HabitTile(
          title: 'Read',
          icon: HabitIcon.read,
          color: HabitColor.indigo,
          onToggle: toggles.add,
          onTap: () => opened++,
        ),
      );
      await tester.tap(find.byType(CompletionCheck));
      expect(toggles, [true]);
      expect(opened, 0);
      await tester.tap(find.text('Read'));
      expect(toggles, [true]);
      expect(opened, 1);
    });

    testWidgets('a read-only check does not react', (tester) async {
      await pumpComponent(
        tester,
        const HabitTile(
          title: 'Read',
          icon: HabitIcon.read,
          color: HabitColor.indigo,
        ),
      );
      await tester.tap(find.byType(CompletionCheck));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tells screen readers its name, streak and state', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        HabitTile(
          title: 'Read',
          icon: HabitIcon.read,
          color: HabitColor.indigo,
          streak: 5,
          streakLabel: '5 day streak',
          onToggle: (_) {},
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(Pressable)),
        isSemantics(
          label: 'Read\n5 day streak',
          isButton: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byType(CompletionCheck)),
        isSemantics(
          label: 'Read',
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  });

  testWidgets('ProgressRing reads out its percentage', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const ProgressRing(value: 0.6, semanticLabel: 'Today'),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(ProgressRing)),
      isSemantics(label: 'Today', value: '60%'),
    );
    semantics.dispose();
  });

  testWidgets('AnimatedCounter ends on the new value', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final value in [9, 10, 1000, 7]) {
      await pumpComponent(tester, AnimatedCounter(value: value));
      await tester.pumpAndSettle();
      final text = value == 1000 ? '1,000' : '$value';
      expect(find.bySemanticsLabel(text), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(text.length));
    }
    semantics.dispose();
  });

  group('AppBottomNavigation', () {
    Widget navigation(int index, ValueChanged<int> onSelected) =>
        AppBottomNavigation(
          selectedIndex: index,
          onSelected: onSelected,
          items: const [
            AppNavigationItem(
              icon: AppIcons.today,
              selectedIcon: AppIcons.todayFill,
              label: 'Today',
            ),
            AppNavigationItem(
              icon: AppIcons.habits,
              selectedIcon: AppIcons.habitsFill,
              label: 'Habits',
            ),
          ],
        );

    testWidgets('reports taps and announces the selected tab', (tester) async {
      final semantics = tester.ensureSemantics();
      int? tapped;
      await pumpComponent(tester, navigation(0, (index) => tapped = index));
      await tester.tap(find.text('Habits'));
      expect(tapped, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Today')),
        isSemantics(isButton: true, isSelected: true),
      );
      semantics.dispose();
    });

    for (final direction in TextDirection.values) {
      testWidgets('the pill sits behind the icon, ${direction.name}', (
        tester,
      ) async {
        await pumpComponent(
          tester,
          navigation(1, (_) {}),
          textDirection: direction,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.byType(AnimatedPositionedDirectional)),
          offsetMoreOrLessEquals(
            tester.getCenter(find.byIcon(AppIcons.habitsFill)),
          ),
        );
      });
    }
  });

  group('CalendarMonth', () {
    Future<List<int>> pumpMonth(WidgetTester tester, {int first = 1}) async {
      final pressed = <int>[];
      await pumpComponent(
        tester,
        CalendarMonth(
          year: 2026,
          month: 6,
          firstWeekday: first,
          stateOf: (day) =>
              day > 20 ? CalendarDayState.disabled : CalendarDayState.none,
          semanticLabelOf: (day) => '$day June',
          onDayPressed: pressed.add,
        ),
      );
      return pressed;
    }

    testWidgets('shows every day and ignores disabled ones', (tester) async {
      final pressed = await pumpMonth(tester);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('31'), findsNothing);
      await tester.tap(find.text('20'));
      await tester.tap(find.text('21'));
      expect(pressed, [20]);
    });

    testWidgets('puts 1 June 2026, a Monday, in the right column', (
      tester,
    ) async {
      double x(String text) => tester.getCenter(find.text(text)).dx;
      await pumpMonth(tester);
      expect(x('1'), lessThan(x('2')));
      expect(x('1'), x('8'));
      await pumpMonth(tester, first: DateTime.sunday);
      // Sunday the 7th now starts the row that Monday the 8th continues.
      expect(x('7'), lessThan(x('8')));
      expect(x('1'), x('8'));
    });
  });

  testWidgets('WeekdayPicker adds and removes days', (tester) async {
    final changes = <Set<int>>[];
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      WeekdayPicker(
        selected: const {1, 3},
        onChanged: changes.add,
        semanticLabelOf: (day) => 'day $day',
      ),
    );
    await tester.tap(find.bySemanticsLabel('day 5'));
    await tester.tap(find.bySemanticsLabel('day 1'));
    expect(changes, [
      {1, 3, 5},
      {3},
    ]);
    semantics.dispose();
  });

  group('overlays', () {
    late BuildContext context;
    Future<void> pumpHost(WidgetTester tester) => pumpComponent(
      tester,
      Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox();
        },
      ),
    );
    const dialog = ConfirmationDialog(
      title: 'Delete habit?',
      body: 'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep it',
      destructive: true,
    );

    testWidgets('the dialog returns the choice', (tester) async {
      await pumpHost(tester);
      for (final (label, expected) in [('Delete', true), ('Keep it', false)]) {
        final result = dialog.show(context);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(await result, expected);
      }
    });

    testWidgets('dismissing the dialog means no', (tester) async {
      await pumpHost(tester);
      final result = dialog.show(context);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('a snack bar replaces the previous one and runs its action', (
      tester,
    ) async {
      var undone = false;
      await pumpHost(tester);
      showAppSnackBar(context, message: 'First');
      await tester.pumpAndSettle();
      showAppSnackBar(
        context,
        message: 'Second',
        actionLabel: 'Undo',
        onAction: () => undone = true,
      );
      await tester.pumpAndSettle();
      expect(find.text('First'), findsNothing);
      await tester.tap(find.text('Undo'));
      expect(undone, isTrue);
    });

    testWidgets('a sheet shows its title and content', (tester) async {
      await pumpHost(tester);
      final closed = showAppBottomSheet<void>(
        context,
        title: 'New habit',
        builder: (_) => const Text('Content'),
      );
      await tester.pumpAndSettle();
      expect(find.text('New habit'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await closed;
    });
  });

  group('reduced motion', () {
    testWidgets('state changes finish at once', (tester) async {
      Widget content({required bool done}) => Column(
        children: [
          ProgressRing(value: done ? 1 : 0),
          CompletionCheck(
            value: done,
            onChanged: (_) {},
            semanticLabel: 'Read',
          ),
          CelebrationBurst(trigger: done, child: const SizedBox.square()),
        ],
      );
      await pumpComponent(tester, content(done: false), reduceMotion: true);
      await tester.pumpAndSettle();
      await pumpComponent(tester, content(done: true), reduceMotion: true);
      await tester.pump();
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the loading state holds still', (tester) async {
      await pumpComponent(
        tester,
        LoadingState.tiles(semanticLabel: 'Loading'),
        reduceMotion: true,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('an entrance only fades', (tester) async {
      await pumpComponent(
        tester,
        const StaggeredEntrance(index: 3, child: Text('Hello')),
        reduceMotion: true,
      );
      final start = tester.getTopLeft(find.text('Hello'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Hello')), start);
    });
  });
}
