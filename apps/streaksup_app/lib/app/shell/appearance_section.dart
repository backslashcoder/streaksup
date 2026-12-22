import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:profile/profile.dart';

/// The theme choice, with its heading.
class AppearanceSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: ProfileLocalizations.of(context).appearance),
        const ThemePreferenceSelector(),
      ],
    );
  }
}
