import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:tracking/src/l10n/tracking_localizations.dart';
import 'package:tracking/src/presentation/cubit/tracking_cubit.dart';
import 'package:tracking/src/presentation/cubit/view_cubits.dart';
import 'package:tracking/src/presentation/pages/habit_detail_page.dart';
import 'package:tracking/src/presentation/widgets/habit_row.dart';

/// All habits, with a filter.
class HabitsPage extends StatelessWidget {
  const new({
    required this.newHabitButton,
    required this.onOpenHabit,
    super.key,
  });

  final Widget newHabitButton;
  final ValueChanged<Habit> onOpenHabit;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    final log = context.watch<TrackingCubit>().state;
    final filter = context.watch<HabitFilterCubit>().state;
    final search = filter.search.trim().toLowerCase();
    final habits = [
      for (final habit in log.habits)
        if (habit.isArchived == filter.archived &&
            (filter.category == null || habit.category == filter.category) &&
            habit.name.toLowerCase().contains(search))
          habit,
    ];
    final active = log.active.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: l10n.habitsTitle,
          description: l10n.habitsSubtitle,
          action: newHabitButton,
        ),
        Section(
          title: l10n.routinesTitle,
          description: l10n.routinesCount(active, log.habits.length - active),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.isAtLeast(Breakpoint.sm) ? 24 : 20,
                  vertical: 20,
                ),
                child: const _Filters(),
              ),
              Box(
                border: BorderSide(color: colors.line),
                sides: const {AxisDirection.up},
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (habits.isEmpty) EmptyText(l10n.noMatches),
                    for (final habit in habits) ...[
                      HabitRow(
                        habit: habit,
                        date: log.today,
                        onOpen: () => onOpenHabit(habit),
                      ),
                      _HabitFigures(habit: habit),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitFigures extends StatelessWidget {
  const new({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final colors = context.colors;
    final log = context.watch<TrackingCubit>().state;
    return Box(
      border: BorderSide(color: colors.line),
      sides: const {AxisDirection.down},
      padding: const EdgeInsets.fromLTRB(70, 0, 24, 8),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.muted),
        child: Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            Text(
              l10n.completion30Days(
                log.percentOn(log.lastDays(30), of: [habit]),
              ),
            ),
            Text(l10n.dayStreak(log.streaks(of: [habit]).current)),
            if (habit.isArchived)
              Transform.translate(
                offset: const Offset(0, -8),
                child: GhostButton(
                  label: l10n.restore,
                  onTap: () =>
                      setHabitArchived(context, habit, isArchived: false),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The active or archived toggle, the search and the category menu, on one
/// line if they fit.
class _Filters extends StatefulWidget {
  const new();

  @override
  State<_Filters> createState() => _FiltersState();
}

class _FiltersState extends State<_Filters> {
  late final _search = TextEditingController(
    text: context.read<HabitFilterCubit>().state.search,
  );

  /// The narrowest widths that hold all three, and the last two.
  static const _oneLine = 483.0;
  static const _twoLines = 315.0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = TrackingLocalizations.of(context);
    final habitsL10n = HabitsLocalizations.of(context);
    final colors = context.colors;
    final cubit = context.read<HabitFilterCubit>();
    final filter = context.watch<HabitFilterCubit>().state;
    final toggle = SegmentedToggle(
      values: const [false, true],
      value: filter.archived,
      labelOf: (archived) => archived ? l10n.filterArchived : l10n.filterActive,
      onChanged: (archived) => cubit.showArchived(archived: archived),
    );
    final search = Box(
      border: BorderSide(color: colors.line),
      radius: BorderRadius.circular(12),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        spacing: 8,
        children: [
          AppIcon(AppIcons.search, size: 18, color: colors.muted),
          Expanded(
            child: AppTextField(
              controller: _search,
              placeholder: l10n.searchHabits,
              bordered: false,
              onChanged: cubit.search,
            ),
          ),
        ],
      ),
    );
    final category = IntrinsicWidth(
      child: AppSelect<HabitCategory?>(
        label: l10n.filterByCategory,
        values: const [null, ...HabitCategory.values],
        value: filter.category,
        labelOf: (category) =>
            category?.label(habitsL10n) ?? l10n.allCategories,
        onChanged: cubit.selectCategory,
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _oneLine) {
          return _line([toggle, Expanded(child: search), category]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            toggle,
            if (constraints.maxWidth >= _twoLines)
              _line([Expanded(child: search), category])
            else ...[
              search,
              category,
            ],
          ],
        );
      },
    );
  }

  Widget _line(List<Widget> children) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: children,
    ),
  );
}
