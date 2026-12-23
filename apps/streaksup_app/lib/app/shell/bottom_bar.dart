import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/shell/destinations.dart';

/// The navigation on a phone. Challenges and achievements are reached from
/// the profile, so its tab covers them.
class BottomBar extends StatelessWidget {
  const new({required this.current, super.key});

  final Destination? current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tabs = [
      (Destination.overview, l10n.tabHome, AppIcons.home),
      (Destination.habits, l10n.tabHabits, AppIcons.habits),
      (Destination.calendar, l10n.calendar, AppIcons.calendar),
      (Destination.analytics, l10n.tabProgress, AppIcons.chart),
      (Destination.settings, l10n.tabProfile, AppIcons.user),
    ];
    final selected = switch (current) {
      .challenges || .achievements => Destination.settings,
      final destination => destination,
    };
    return Semantics(
      container: true,
      label: l10n.mainNavigation,
      child: Box(
        color: colors.panel,
        border: BorderSide(color: colors.line),
        sides: const {AxisDirection.up},
        padding: EdgeInsets.fromLTRB(
          4,
          4,
          4,
          max(4, MediaQuery.paddingOf(context).bottom),
        ),
        child: Row(
          children: [
            for (final (destination, label, icon) in tabs)
              Expanded(
                child: _Tab(
                  label: label,
                  icon: icon,
                  selected: destination == selected,
                  onTap: () => context.go(destination.path),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppIcons icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.accent : colors.muted;
    return Tappable(
      onTap: onTap,
      label: label,
      selected: selected,
      builder: (context, states) => Box(
        color: selected || states.hovered ? colors.soft : null,
        radius: BorderRadius.circular(12),
        minHeight: 53,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            AppIcon(icon, size: 19, color: foreground),
            // Long labels shrink on narrow phones instead of wrapping.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTypography.semibold.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
