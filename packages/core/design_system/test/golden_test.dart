@TestOn('windows')
library;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pictures of the components. They are made on Windows and only match there.
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('components in the $name theme', (tester) async {
      tester.view
        ..physicalSize = const Size(760, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final text = TextEditingController(text: 'Alex Morgan');
      addTearDown(text.dispose);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: _Sheet(text),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(_Sheet),
        matchesGoldenFile('goldens/components_$name.png'),
      );
    });
  }
}

class _Sheet extends StatelessWidget {
  const new(this.text);

  final TextEditingController text;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.paper,
    textStyle: AppTypography.body.copyWith(color: context.colors.ink),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          PageHeader(
            eyebrow: 'WEDNESDAY, DECEMBER 23',
            title: 'Good evening, Alex.',
            description: 'Your consistency is paying off.',
            action: PrimaryButton(
              label: 'New habit',
              icon: AppIcons.plus,
              onTap: () {},
            ),
          ),
          const Row(
            spacing: 20,
            children: [
              Expanded(
                child: StatCard(
                  title: 'Current streak',
                  value: '13 days',
                  caption: 'Keep the momentum',
                  icon: AppIcons.flame,
                  tone: AppTone.coral,
                ),
              ),
              Expanded(
                child: StatCard(
                  title: 'Total completions',
                  value: '181',
                  caption: 'Habits checked off',
                  icon: AppIcons.check,
                  tone: AppTone.mint,
                ),
              ),
            ],
          ),
          Section(
            title: 'Your profile',
            description: 'Personalize how you appear.',
            action: GhostButton(
              label: 'View all',
              trailing: AppIcons.arrow,
              onTap: () {},
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  AppTextField(controller: text),
                  Row(
                    spacing: 16,
                    children: [
                      SizedBox(
                        width: 160,
                        child: AppSelect(
                          values: const ['Light', 'Dark'],
                          value: 'Light',
                          labelOf: (value) => value,
                          onChanged: (_) {},
                        ),
                      ),
                      SegmentedToggle(
                        values: const ['Active', 'Archived'],
                        value: 'Active',
                        labelOf: (value) => value,
                        onChanged: (_) {},
                      ),
                      const AppCheckbox(value: true),
                      const AppCheckbox(value: false),
                      const PillLabel('Unlocked'),
                      const Avatar(name: 'Alex Morgan'),
                    ],
                  ),
                  const Meter(value: .6, label: 'Progress'),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
