import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Every component in every state, for checking the design on a device.
///
/// Only debug builds contain it, so its text is not localized.
class ComponentGalleryPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ComponentGalleryPage> createState() => _ComponentGalleryPageState();
}

class _ComponentGalleryPageState extends State<ComponentGalleryPage> {
  bool? _dark;
  double _textScale = 1;
  bool _reduceMotion = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final dark = _dark ?? Theme.of(context).brightness == Brightness.dark;
    return Theme(
      data: dark ? AppTheme.dark() : AppTheme.light(),
      child: MediaQuery(
        data: media.copyWith(
          textScaler: TextScaler.linear(_textScale),
          disableAnimations: _reduceMotion || media.disableAnimations,
        ),
        child: Scaffold(
          appBar: AppBar(title: const Text('Component gallery')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  SecondaryButton(
                    label: dark ? 'Light theme' : 'Dark theme',
                    expand: false,
                    onPressed: () => setState(() => _dark = !dark),
                  ),
                  SecondaryButton(
                    label: 'Text ×$_textScale',
                    expand: false,
                    onPressed: () => setState(
                      () => _textScale = switch (_textScale) {
                        1 => 1.5,
                        1.5 => 2,
                        _ => 1,
                      },
                    ),
                  ),
                  SecondaryButton(
                    label: _reduceMotion ? 'Full motion' : 'Reduced motion',
                    expand: false,
                    onPressed: () =>
                        setState(() => _reduceMotion = !_reduceMotion),
                  ),
                ],
              ),
              const _Buttons(),
              const _Inputs(),
              const _Tiles(),
              const _Progress(),
              const _Calendars(),
              const _Pickers(),
              const _Badges(),
              const _Overlays(),
              const _ScreenStates(),
              const _TypeScale(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          SectionHeader(title: title),
          ...children,
        ],
      ),
    );
  }
}

void _noop() {}

class _Buttons extends StatefulWidget {
  const new();

  @override
  State<_Buttons> createState() => _ButtonsState();
}

class _ButtonsState extends State<_Buttons> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Buttons',
      children: [
        PrimaryButton(
          label: 'Tap to toggle loading below',
          onPressed: () => setState(() => _loading = !_loading),
        ),
        PrimaryButton(
          label: 'Create habit',
          icon: AppIcons.add,
          loading: _loading,
          onPressed: _noop,
        ),
        const PrimaryButton(label: 'Disabled', onPressed: null),
        const PrimaryButton.destructive(
          label: 'Delete habit',
          onPressed: _noop,
        ),
        const SecondaryButton(label: 'Outline', onPressed: _noop),
        const SecondaryButton.tonal(label: 'Tonal', onPressed: _noop),
        const Wrap(
          spacing: AppSpacing.xs,
          children: [
            AppTextButton(label: 'Text button', onPressed: _noop),
            AppIconButton(icon: AppIcons.edit, label: 'Edit', onPressed: _noop),
            AppIconButton(
              icon: AppIcons.bell,
              label: 'Reminders',
              style: AppIconButtonStyle.tonal,
              onPressed: _noop,
            ),
            AppIconButton(
              icon: AppIcons.add,
              label: 'Add',
              style: AppIconButtonStyle.filled,
              onPressed: _noop,
            ),
          ],
        ),
      ],
    );
  }
}

class _Inputs extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Inputs',
      children: [
        AppTextField(label: 'Name', hint: 'Read 20 pages'),
        AppPasswordField(
          label: 'Password',
          showLabel: 'Show password',
          hideLabel: 'Hide password',
        ),
        AppTextField(label: 'With an error', errorText: 'Enter a name'),
        AppTextField(label: 'Disabled', enabled: false),
      ],
    );
  }
}

class _Tiles extends StatefulWidget {
  const new();

  @override
  State<_Tiles> createState() => _TilesState();
}

class _TilesState extends State<_Tiles> {
  bool _read = false;
  bool _run = true;

  @override
  Widget build(BuildContext context) {
    final streak = _read ? 7 : 6;
    return _Section(
      title: 'Cards and habit tiles',
      children: [
        CelebrationBurst(
          trigger: _read,
          child: HabitTile(
            title: 'Read 20 pages',
            subtitle: 'Every day',
            icon: HabitIcon.read,
            color: HabitColor.indigo,
            streak: streak,
            streakLabel: '$streak day streak',
            isMilestone: _read,
            completed: _read,
            onToggle: (value) => setState(() => _read = value),
            onTap: _noop,
          ),
        ),
        HabitTile(
          title: 'Run',
          subtitle: 'Mon, Wed, Fri',
          icon: HabitIcon.run,
          color: HabitColor.teal,
          completed: _run,
          onToggle: (value) => setState(() => _run = value),
          onTap: _noop,
        ),
        const HabitTile(
          title: 'A habit with a long name that needs a second line',
          subtitle: 'Not editable',
          icon: HabitIcon.meditate,
          color: HabitColor.violet,
          streak: 0,
          streakLabel: 'No streak',
          onTap: _noop,
        ),
        const AppCard(
          onTap: _noop,
          child: SizedBox(width: double.infinity, child: Text('Flat card')),
        ),
        const AppCard.raised(
          child: SizedBox(width: double.infinity, child: Text('Raised card')),
        ),
        const _LoadingTiles(),
      ],
    );
  }
}

class _LoadingTiles extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      LoadingState.tiles(semanticLabel: 'Loading', count: 2);
}

class _Progress extends StatefulWidget {
  const new();

  @override
  State<_Progress> createState() => _ProgressState();
}

class _ProgressState extends State<_Progress> {
  int _done = 2;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Progress',
      children: [
        Center(
          child: ProgressRing(
            value: _done / 5,
            size: 160,
            stroke: 16,
            semanticLabel: 'Today',
            center: AnimatedCounter(
              value: _done * 20,
              style: AppTypography.display,
            ),
          ),
        ),
        ProgressBar(value: _done / 5, semanticLabel: 'Today'),
        SecondaryButton(
          label: 'Next value',
          onPressed: () => setState(() => _done = (_done + 1) % 6),
        ),
      ],
    );
  }
}

class _Calendars extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Calendars',
      children: [
        CalendarMonth(
          year: 2026,
          month: 6,
          today: 17,
          stateOf: (day) => switch (day) {
            > 17 => CalendarDayState.disabled,
            17 => CalendarDayState.scheduled,
            10 => CalendarDayState.missed,
            6 => CalendarDayState.extra,
            _ when day % 7 == 6 || day % 7 == 0 => CalendarDayState.none,
            _ => CalendarDayState.completed,
          },
          semanticLabelOf: (day) => '$day June',
          onDayPressed: (_) {},
        ),
        CalendarHeatmap(
          semanticLabel: 'Sample heatmap',
          weeks: [
            for (var week = 0; week < 18; week++)
              [
                for (var day = 0; day < 7; day++)
                  if (day == 6) null else (week * 3 + day * 5) % 5,
              ],
          ],
        ),
      ],
    );
  }
}

class _Pickers extends StatefulWidget {
  const new();

  @override
  State<_Pickers> createState() => _PickersState();
}

class _PickersState extends State<_Pickers> {
  Set<int> _days = {DateTime.monday, DateTime.wednesday, DateTime.friday};
  HabitColor _color = HabitColor.teal;
  HabitIcon _icon = HabitIcon.read;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Pickers',
      children: [
        WeekdayPicker(
          selected: _days,
          onChanged: (days) => setState(() => _days = days),
          semanticLabelOf: (weekday) => 'Weekday $weekday',
        ),
        ColorSwatchPicker(
          selected: _color,
          onChanged: (color) => setState(() => _color = color),
          semanticLabelOf: (color) => color.name,
        ),
        IconPicker(
          selected: _icon,
          color: _color,
          onChanged: (icon) => setState(() => _icon = icon),
          semanticLabelOf: (icon) => icon.name,
        ),
      ],
    );
  }
}

class _Badges extends StatefulWidget {
  const new();

  @override
  State<_Badges> createState() => _BadgesState();
}

class _BadgesState extends State<_Badges> {
  bool _locked = false;

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Achievements',
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final tier in AchievementTier.values)
              AchievementBadge(
                icon: AppIcons.trophyFill,
                tier: tier,
                locked: _locked,
                semanticLabel: tier.name,
              ),
          ],
        ),
        SecondaryButton(
          label: _locked ? 'Unlock' : 'Lock',
          onPressed: () => setState(() => _locked = !_locked),
        ),
      ],
    );
  }
}

class _Overlays extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: 'Overlays',
      children: [
        SecondaryButton(
          label: 'Dialog',
          onPressed: () => unawaited(
            const ConfirmationDialog(
              title: 'Delete habit?',
              body: 'Its history is deleted too. This cannot be undone.',
              confirmLabel: 'Delete habit',
              cancelLabel: 'Keep it',
              destructive: true,
            ).show(context),
          ),
        ),
        SecondaryButton(
          label: 'Bottom sheet',
          onPressed: () => unawaited(
            showAppBottomSheet<void>(
              context,
              title: 'New habit',
              builder: (_) => const AppTextField(label: 'Name'),
            ),
          ),
        ),
        for (final kind in AppSnackBarKind.values)
          SecondaryButton(
            label: 'Snack bar: ${kind.name}',
            onPressed: () => showAppSnackBar(
              context,
              message: 'This is the ${kind.name} style.',
              kind: kind,
              actionLabel: 'Undo',
              onAction: _noop,
            ),
          ),
      ],
    );
  }
}

class _ScreenStates extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Screen states',
      children: [
        EmptyState(
          title: 'No habits yet',
          body: 'Start with one small thing you can do every day.',
          actionLabel: 'Create habit',
          onAction: _noop,
        ),
        ErrorState(
          title: "Couldn't load your habits",
          body: 'Check your connection and try again.',
          icon: AppIcons.offline,
          retryLabel: 'Try again',
          onRetry: _noop,
        ),
      ],
    );
  }
}

class _TypeScale extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const _Section(
      title: 'Typography',
      children: [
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
      ],
    );
  }
}
