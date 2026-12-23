import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/src/domain/entities/habit.dart';
import 'package:habits/src/l10n/habits_localizations.dart';
import 'package:habits/src/presentation/cubit/habits_cubit.dart';
import 'package:habits/src/presentation/habit_style.dart';
import 'package:intl/intl.dart';

/// Opens the editor for [habit], or for a new one that starts [today].
Future<void> showHabitEditor(
  BuildContext context, {
  required LocalDate today,
  Habit? habit,
}) async {
  final cubit = context.read<HabitsCubit>();
  final l10n = HabitsLocalizations.of(context);
  final saved = await showAppDialog<Habit>(
    context,
    builder: (_) => _HabitEditor(habit: habit, today: today),
  );
  if (saved == null || !await cubit.save(saved) || !context.mounted) return;
  showToast(context, habit == null ? l10n.habitAdded : l10n.habitUpdated);
}

enum _Frequency { daily, weekdays, custom }

class _HabitEditor extends StatefulWidget {
  const new({required this.habit, required this.today});

  final Habit? habit;
  final LocalDate today;

  @override
  State<_HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends State<_HabitEditor> {
  late final _name = TextEditingController(text: widget.habit?.name);
  late final _description = TextEditingController(
    text: widget.habit?.description,
  );
  late HabitCategory _category = widget.habit?.category ?? .mindfulness;
  late Set<Weekday> _days = widget.habit?.days ?? Habit.everyDay;
  late LocalDate _start = widget.habit?.start ?? widget.today;
  late LocalTimeOfDay? _reminder = widget.habit?.reminder;
  late HabitIcon _icon = widget.habit?.icon ?? .sun;
  late HabitTone _tone = widget.habit?.tone ?? .violet;
  late _Frequency _frequency = _days.length == Weekday.values.length
      ? .daily
      : _days.length == Habit.weekdays.length &&
            _days.containsAll(Habit.weekdays)
      ? .weekdays
      : .custom;

  bool get _isValid => _name.text.trim().isNotEmpty && _days.isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_isValid) return;
    Navigator.pop(
      context,
      Habit(
        id: widget.habit?.id ?? HabitId.generate(),
        name: _name.text.trim(),
        description: _description.text,
        category: _category,
        icon: _icon,
        tone: _tone,
        days: _days,
        start: _start,
        reminder: _reminder,
        isArchived: widget.habit?.isArchived ?? false,
      ),
    );
  }

  void _changeFrequency(_Frequency frequency) => setState(() {
    _frequency = frequency;
    _days = switch (frequency) {
      .daily => Habit.everyDay,
      .weekdays => Habit.weekdays,
      .custom => _days,
    };
  });

  Future<void> _pickStart() async {
    DateTime toDateTime(LocalDate date) =>
        DateTime(date.year, date.month, date.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: toDateTime(_start),
      firstDate: DateTime(2000),
      lastDate: toDateTime(widget.today.addDays(3650)),
    );
    if (picked == null || !mounted) return;
    setState(() => _start = LocalDate.fromDateTime(picked));
  }

  Future<void> _pickReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _reminder?.hour ?? 9,
        minute: _reminder?.minute ?? 0,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminder = LocalTimeOfDay(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = HabitsLocalizations.of(context);
    final colors = context.colors;
    final wide = context.isAtLeast(Breakpoint.sm);
    return DefaultTextStyle(
      style: AppTypography.body.copyWith(color: colors.ink),
      child: Padding(
        padding: EdgeInsets.all(wide ? 28 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            _EditorHeader(isNew: widget.habit == null),
            Field(
              label: l10n.nameLabel,
              child: AppTextField(
                controller: _name,
                placeholder: l10n.namePlaceholder,
                maxLength: Habit.maxNameLength,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
              ),
            ),
            Field(
              label: l10n.descriptionLabel,
              child: AppTextField(
                controller: _description,
                placeholder: l10n.descriptionPlaceholder,
                maxLength: Habit.maxDescriptionLength,
                lines: 2,
              ),
            ),
            _Pair(
              Field(
                label: l10n.categoryLabel,
                child: AppSelect(
                  values: HabitCategory.values,
                  value: _category,
                  labelOf: (category) => category.label(l10n),
                  onChanged: (category) => setState(() => _category = category),
                ),
              ),
              Field(
                label: l10n.frequencyLabel,
                child: AppSelect(
                  values: _Frequency.values,
                  value: _frequency,
                  labelOf: (frequency) => switch (frequency) {
                    .daily => l10n.frequencyDaily,
                    .weekdays => l10n.frequencyWeekdays,
                    .custom => l10n.frequencyCustom,
                  },
                  onChanged: _changeFrequency,
                ),
              ),
            ),
            if (_frequency == .custom)
              _Options(
                label: l10n.repeatOn,
                labelGap: 8,
                gap: 4,
                children: [
                  for (final day in Weekday.values)
                    _DayButton(
                      day: day,
                      selected: _days.contains(day),
                      onTap: () => setState(
                        () => _days = _days.contains(day)
                            ? _days.difference({day})
                            : {..._days, day},
                      ),
                    ),
                ],
              ),
            _Pair(
              Field(
                label: l10n.startDateLabel,
                child: PickerControl(
                  text: [
                    _start.day.toString().padLeft(2, '0'),
                    _start.month.toString().padLeft(2, '0'),
                    _start.year,
                  ].join('-'),
                  glyph: PickerGlyph.calendar,
                  onTap: _pickStart,
                ),
              ),
              Field(
                label: l10n.reminderLabel,
                child: PickerControl(
                  text: _reminder?.toIso() ?? '--:--',
                  glyph: PickerGlyph.clock,
                  onTap: _pickReminder,
                  onClear: _reminder == null
                      ? null
                      : () => setState(() => _reminder = null),
                  clearLabel: l10n.clearReminder,
                ),
              ),
            ),
            _Options(
              label: l10n.iconLabel,
              labelGap: 4,
              gap: 6,
              children: [
                for (final icon in HabitIcon.values)
                  GhostButton.icon(
                    icon: icon.glyph,
                    semanticLabel: l10n.iconOption(icon.label(l10n)),
                    selected: icon == _icon,
                    border: icon == _icon ? colors.accent : colors.line,
                    background: icon == _icon ? colors.soft : null,
                    onTap: () => setState(() => _icon = icon),
                  ),
              ],
            ),
            _Options(
              label: l10n.colorLabel,
              labelGap: 0,
              gap: 4,
              children: [
                for (final tone in HabitTone.values)
                  _ToneButton(
                    tone: tone,
                    selected: tone == _tone,
                    onTap: () => setState(() => _tone = tone),
                  ),
              ],
            ),
            _EditorActions(onSave: _isValid ? _save : null),
          ],
        ),
      ),
    );
  }
}

class _EditorHeader extends StatelessWidget {
  const new({required this.isNew});

  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final l10n = HabitsLocalizations.of(context);
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              AppText(
                isNew ? l10n.createHabit : l10n.editHabit,
                style: AppTypography.display(24, height: 32 / 24),
                isHeader: true,
              ),
              Text(
                l10n.editorSubtitle,
                style: TextStyle(color: context.colors.muted),
              ),
            ],
          ),
        ),
        GhostButton.icon(
          icon: AppIcons.close,
          semanticLabel: l10n.closeEditor,
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _EditorActions extends StatelessWidget {
  const new({required this.onSave});

  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = HabitsLocalizations.of(context);
    final save = PrimaryButton(label: l10n.saveHabit, onTap: onSave);
    return Box(
      border: BorderSide(color: context.colors.line),
      sides: const {AxisDirection.up},
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          GhostButton(label: l10n.cancel, onTap: () => Navigator.pop(context)),
          if (context.isAtLeast(Breakpoint.sm)) save else Expanded(child: save),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const new(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );
}

class _Options extends StatelessWidget {
  const new({
    required this.label,
    required this.labelGap,
    required this.gap,
    required this.children,
  });

  final String label;
  final double labelGap;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: labelGap,
    children: [
      Text(label, style: AppTypography.semibold),
      Wrap(spacing: gap, runSpacing: gap, children: children),
    ],
  );
}

class _DayButton extends StatelessWidget {
  const new({required this.day, required this.selected, required this.onTap});

  final Weekday day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    // 1 January 2024 was a Monday.
    final name = DateFormat.E(locale).format(DateTime(2024, 1, day.isoNumber));
    return Tappable(
      onTap: onTap,
      toggled: selected,
      builder: (context, _) => Box(
        color: selected ? colors.soft : colors.panel,
        border: BorderSide(color: selected ? colors.accent : colors.line),
        radius: BorderRadius.circular(12),
        minHeight: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            name,
            style: selected
                ? AppTypography.bold.copyWith(color: colors.accent)
                : null,
          ),
        ),
      ),
    );
  }
}

class _ToneButton extends StatelessWidget {
  const new({required this.tone, required this.selected, required this.onTap});

  final HabitTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = HabitsLocalizations.of(context);
    final colors = context.colors;
    return Tappable(
      onTap: onTap,
      label: l10n.colorOption(tone.label(l10n)),
      selected: selected,
      focusColor: colors.accent,
      builder: (context, states) => ColorFade(
        color: states.hovered ? colors.soft : colors.soft.withValues(alpha: 0),
        builder: (color) => Box(
          color: color,
          border: BorderSide(
            color: selected ? colors.accent : const Color(0x00000000),
          ),
          radius: BorderRadius.circular(12),
          width: 44,
          height: 44,
          child: Center(
            child: Box(
              color: tone.colors.background,
              radius: BorderRadius.circular(12),
              width: 24,
              height: 24,
              child: selected
                  ? Center(
                      child: AppIcon(
                        AppIcons.check,
                        size: 15,
                        color: tone.colors.foreground,
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
