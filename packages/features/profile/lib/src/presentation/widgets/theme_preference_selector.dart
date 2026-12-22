import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';
import 'package:profile/src/l10n/profile_localizations.dart';
import 'package:profile/src/presentation/cubit/theme_cubit.dart';

/// Lets the user choose a theme. Needs a [ThemeCubit] above it.
class ThemePreferenceSelector extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context);
    return SegmentedButton<ThemePreference>(
      segments: [
        for (final preference in ThemePreference.values)
          ButtonSegment(
            value: preference,
            label: Text(switch (preference) {
              ThemePreference.system => l10n.themeSystem,
              ThemePreference.light => l10n.themeLight,
              ThemePreference.dark => l10n.themeDark,
            }),
          ),
      ],
      selectedIcon: const Icon(AppIcons.check),
      selected: {context.watch<ThemeCubit>().state},
      onSelectionChanged: (selection) =>
          context.read<ThemeCubit>().select(selection.single),
    );
  }
}
