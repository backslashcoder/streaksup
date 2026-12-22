import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump.dart';

void _noop() {}

String _dayLabel(int day) => '$day June';

/// Each entry becomes one image per variant. The number is the height.
final Map<String, (double, Widget)> _sheets = {
  'buttons': (
    540,
    const _Sheet([
      PrimaryButton(label: 'Create habit', onPressed: _noop),
      PrimaryButton(
        label: 'Create habit',
        icon: AppIcons.add,
        onPressed: _noop,
      ),
      PrimaryButton(label: 'Create habit', onPressed: null),
      PrimaryButton.destructive(label: 'Delete habit', onPressed: _noop),
      SecondaryButton(label: 'Not now', onPressed: _noop),
      SecondaryButton.tonal(label: 'Edit habit', onPressed: _noop),
      AppTextButton(label: 'Skip', onPressed: _noop),
      Row(
        spacing: 8,
        children: [
          AppIconButton(icon: AppIcons.edit, label: 'Edit', onPressed: _noop),
          AppIconButton(
            icon: AppIcons.bell,
            label: 'Remind',
            style: AppIconButtonStyle.tonal,
            onPressed: _noop,
          ),
          AppIconButton(
            icon: AppIcons.add,
            label: 'Add',
            style: AppIconButtonStyle.filled,
            onPressed: _noop,
          ),
          AppIconButton(
            icon: AppIcons.add,
            label: 'Add',
            style: AppIconButtonStyle.filled,
            onPressed: null,
          ),
        ],
      ),
    ]),
  ),
  'inputs': (
    430,
    _Sheet([
      const AppTextField(label: 'Name', hint: 'Read 20 pages'),
      AppTextField(
        label: 'Name',
        controller: TextEditingController(text: 'Read 20 pages'),
      ),
      AppPasswordField(
        label: 'Password',
        showLabel: 'Show password',
        hideLabel: 'Hide password',
        controller: TextEditingController(text: 'secret'),
      ),
      const AppTextField(label: 'Name', errorText: 'Enter a name'),
      const AppTextField(label: 'Name', enabled: false),
    ]),
  ),
  'tiles': (
    560,
    _Sheet([
      const SectionHeader(
        title: 'Today',
        actionLabel: 'See all',
        onAction: _noop,
      ),
      HabitTile(
        title: 'Read 20 pages',
        subtitle: 'Every day',
        icon: HabitIcon.read,
        color: HabitColor.indigo,
        streak: 5,
        streakLabel: '5 day streak',
        onToggle: (_) {},
        onTap: _noop,
      ),
      HabitTile(
        title: 'Run',
        subtitle: 'Mon, Wed, Fri',
        icon: HabitIcon.run,
        color: HabitColor.teal,
        streak: 30,
        streakLabel: '30 day streak',
        isMilestone: true,
        completed: true,
        onToggle: (_) {},
        onTap: _noop,
      ),
      const HabitTile(
        title: 'A habit with quite a long name that needs a second line',
        icon: HabitIcon.meditate,
        color: HabitColor.violet,
        streak: 0,
        streakLabel: 'No streak',
      ),
      const HabitTile(
        title: 'Drink water',
        icon: HabitIcon.water,
        color: HabitColor.ocean,
        showCheck: false,
        onTap: _noop,
      ),
      const AppCard(child: Text('Flat card')),
      const AppCard.raised(child: Text('Raised card')),
    ]),
  ),
  'progress': (
    300,
    const _Sheet([
      Row(
        spacing: 16,
        children: [
          ProgressRing(
            value: 0.6,
            center: AnimatedCounter(
              value: 60,
              style: AppTypography.headlineLarge,
            ),
          ),
          ProgressRing(value: 0, size: 64, stroke: 8),
          ProgressRing(value: 1, size: 64, stroke: 8),
        ],
      ),
      ProgressBar(value: 0),
      ProgressBar(value: 0.4),
      ProgressBar(value: 1),
      AnimatedCounter(value: 1280, style: AppTypography.displayHero),
    ]),
  ),
  'calendar': (
    530,
    _Sheet([
      CalendarMonth(
        year: 2026,
        month: 6,
        today: 17,
        color: HabitColor.teal,
        stateOf: (day) => switch (day) {
          > 17 => CalendarDayState.disabled,
          17 => CalendarDayState.scheduled,
          10 => CalendarDayState.missed,
          6 => CalendarDayState.extra,
          7 || 13 || 14 => CalendarDayState.none,
          _ => CalendarDayState.completed,
        },
        semanticLabelOf: _dayLabel,
        onDayPressed: (_) {},
      ),
      CalendarHeatmap(
        semanticLabel: 'Heatmap',
        weeks: [
          for (var week = 0; week < 16; week++)
            [
              for (var day = 0; day < 7; day++)
                if (day == 6) null else (week + day) % 5,
            ],
        ],
      ),
      WeekdayPicker(
        selected: const {1, 3, 5},
        onChanged: (_) {},
        semanticLabelOf: (day) => '$day',
      ),
    ]),
  ),
  'pickers': (
    710,
    _Sheet([
      ColorSwatchPicker(
        selected: HabitColor.teal,
        onChanged: (_) {},
        semanticLabelOf: (color) => color.name,
      ),
      IconPicker(
        selected: HabitIcon.read,
        color: HabitColor.teal,
        onChanged: (_) {},
        semanticLabelOf: (icon) => icon.name,
      ),
    ]),
  ),
  'states': (
    790,
    _Sheet([
      const EmptyState(
        title: 'No habits yet',
        body: 'Start with one small thing you can do every day.',
        actionLabel: 'Create habit',
        onAction: _noop,
      ),
      const ErrorState(
        title: "Couldn't load your habits",
        body: 'Check your connection and try again.',
        icon: AppIcons.offline,
        retryLabel: 'Try again',
        onRetry: _noop,
      ),
      LoadingState.tiles(semanticLabel: 'Loading', count: 2),
    ]),
  ),
  'badges': (
    110,
    const _Sheet([
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          AchievementBadge(
            icon: AppIcons.trophyFill,
            tier: AchievementTier.bronze,
            semanticLabel: 'Bronze',
          ),
          AchievementBadge(
            icon: AppIcons.medalFill,
            tier: AchievementTier.silver,
            semanticLabel: 'Silver',
          ),
          AchievementBadge(
            icon: AppIcons.starFill,
            tier: AchievementTier.gold,
            semanticLabel: 'Gold',
          ),
          AchievementBadge(
            icon: AppIcons.starFill,
            tier: AchievementTier.gold,
            locked: true,
            semanticLabel: 'Locked',
          ),
        ],
      ),
    ]),
  ),
  'navigation': (
    100,
    AppBottomNavigation(
      selectedIndex: 1,
      onSelected: (_) {},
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
        AppNavigationItem(
          icon: AppIcons.insights,
          selectedIcon: AppIcons.insightsFill,
          label: 'Insights',
        ),
        AppNavigationItem(
          icon: AppIcons.profile,
          selectedIcon: AppIcons.profileFill,
          label: 'Profile',
        ),
      ],
    ),
  ),
  'dialog': (
    320,
    const ConfirmationDialog(
      title: 'Delete habit?',
      body: 'Its history is deleted too. This cannot be undone.',
      confirmLabel: 'Delete habit',
      cancelLabel: 'Keep it',
      destructive: true,
    ),
  ),
  'typography': (
    530,
    const _Sheet([
      Text('Hero 128', style: AppTypography.displayHero),
      Text('Display 42', style: AppTypography.display),
      Text('Headline large', style: AppTypography.headlineLarge),
      Text('Headline small', style: AppTypography.headlineSmall),
      Text('Title large', style: AppTypography.titleLarge),
      Text('Title medium', style: AppTypography.titleMedium),
      Text('Title small', style: AppTypography.titleSmall),
      Text('Body large', style: AppTypography.bodyLarge),
      Text('Body medium', style: AppTypography.bodyMedium),
      Text('Label large', style: AppTypography.labelLarge),
      Text('Label medium', style: AppTypography.labelMedium),
      Text('Caption', style: AppTypography.caption),
      Text('OVERLINE', style: AppTypography.overline),
    ]),
  ),
};

class _Sheet extends StatelessWidget {
  const new(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: children,
  );
}

/// Each system smooths edges differently, so the images only match where they
/// were made. CI has a Windows job for them.
final bool _skipGoldens = !Platform.isWindows;

void main() {
  for (final MapEntry(key: name, value: (height, sheet)) in _sheets.entries) {
    for (final (variant, dark, textScale) in [
      ('light', false, 1.0),
      ('dark', true, 1.0),
      ('large_text', false, 1.5),
    ]) {
      testWidgets('$name, $variant', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = Size(390, height * textScale);
        addTearDown(tester.view.reset);
        await pumpComponent(tester, sheet, dark: dark, textScale: textScale);
        // Not pumpAndSettle: the loading state never settles.
        await tester.pump(const Duration(seconds: 2));
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_$variant.png'),
        );
        // Stops the loading animation before the test ends.
        await tester.pumpWidget(const SizedBox());
      }, skip: _skipGoldens);
    }

    testWidgets('$name fits a small screen at 200% text', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);
      // An overflow fails the test.
      await pumpComponent(tester, sheet, textScale: 2);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
