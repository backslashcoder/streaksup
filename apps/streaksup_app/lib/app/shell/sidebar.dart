import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/shell/destinations.dart';

/// The sidebar. Below [Breakpoint.lg] only its icons are left.
class Sidebar extends StatelessWidget {
  const new({required this.current, super.key});

  final Destination? current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final expanded = context.isAtLeast(Breakpoint.lg);
    final wide = context.isAtLeast(Breakpoint.xl);
    return Box(
      color: colors.panel,
      border: BorderSide(color: colors.line),
      sides: const {AxisDirection.right},
      width: wide
          ? 238
          : expanded
          ? 210
          : 76,
      padding: EdgeInsets.symmetric(
        horizontal: wide
            ? 20
            : expanded
            ? 16
            : 12,
      ),
      // Scrolls only in a window too low for everything.
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Tappable(
                  onTap: () => context.go(Routes.overview),
                  label: l10n.home,
                  builder: (context, _) => Container(
                    height: 44,
                    alignment: expanded
                        ? Alignment.centerLeft
                        : Alignment.center,
                    padding: EdgeInsets.symmetric(horizontal: expanded ? 8 : 0),
                    child: expanded ? const Brand() : const BrandMark(),
                  ),
                ),
                const SizedBox(height: 36),
                if (expanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: AppText(
                      l10n.workspaceCaps,
                      style: AppTypography.caps.copyWith(
                        letterSpacing: 12 * .14,
                        color: colors.muted,
                      ),
                    ),
                  ),
                for (final destination in Destination.values)
                  if (destination != Destination.settings)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: _NavigationItem(
                        destination: destination,
                        selected: destination == current,
                        expanded: expanded,
                      ),
                    ),
                const SizedBox(height: 16),
                const Spacer(),
                if (expanded) const _Motto(),
                _SettingsItem(
                  selected: current == Destination.settings,
                  expanded: expanded,
                ),
                const SizedBox(height: 8),
                _ProfileItem(expanded: expanded),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const new({
    required this.destination,
    required this.selected,
    required this.expanded,
  });

  final Destination destination;
  final bool selected;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = destination.label(context.l10n);
    final item = Tappable(
      onTap: () => context.go(destination.path),
      label: label,
      selected: selected,
      radius: 11,
      builder: (context, states) {
        final foreground = selected
            ? colors.accent
            : states.hovered
            ? colors.ink
            : colors.muted;
        return ColorFade(
          color: selected || states.hovered
              ? colors.soft
              : colors.soft.withValues(alpha: 0),
          builder: (color) => Box(
            color: color,
            radius: BorderRadius.circular(11),
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: expanded ? 12 : 8),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              spacing: 12,
              children: [
                AppIcon(destination.icon, size: 19, color: foreground),
                if (expanded)
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.semibold.copyWith(color: foreground),
                    ),
                  ),
                if (expanded && selected) Dot(color: colors.accent, size: 6),
              ],
            ),
          ),
        );
      },
    );
    return expanded ? item : Tooltip(message: label, child: item);
  }
}

/// The card with the promise of the app.
class _Motto extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Box(
        color: colors.soft,
        border: BorderSide(color: colors.line),
        radius: BorderRadius.circular(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: [
              Positioned(
                right: -16,
                bottom: -24,
                child: CustomPaint(
                  size: const Size.square(96),
                  painter: _RipplePainter(colors.accent.withValues(alpha: .2)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppIcon(AppIcons.spark, size: 17, color: colors.accent),
                    const SizedBox(height: 8),
                    Text(l10n.mottoFirst, style: AppTypography.bold),
                    Text(
                      l10n.mottoSecond,
                      style: TextStyle(color: colors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    canvas
      ..translate(55, 60)
      ..rotate(-40 * math.pi / 180);
    for (var i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 2 * (35 + i * 7),
          height: 2 * (17 + i * 7),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter oldDelegate) => oldDelegate.color != color;
}

class _SettingsItem extends StatelessWidget {
  const new({required this.selected, required this.expanded});

  final bool selected;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = context.l10n.settings;
    final item = Tappable(
      onTap: () => context.go(Routes.settings),
      label: label,
      selected: selected,
      builder: (context, states) => ColorFade(
        color: selected || states.hovered
            ? colors.soft
            : colors.soft.withValues(alpha: 0),
        builder: (color) => Box(
          color: color,
          radius: BorderRadius.circular(12),
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: expanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            spacing: 8,
            children: [
              AppIcon(AppIcons.settings, size: 19, color: colors.muted),
              if (expanded)
                Flexible(
                  child: Text(
                    label,
                    style: AppTypography.semibold.copyWith(color: colors.muted),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return expanded ? item : Tooltip(message: label, child: item);
  }
}

class _ProfileItem extends StatelessWidget {
  const new({required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final name = context.watch<ProfileCubit>().state.name;
    return Tappable(
      onTap: () => context.go(Routes.settings),
      label: l10n.openProfile,
      builder: (context, states) => Box(
        color: states.hovered ? colors.soft : null,
        border: BorderSide(color: colors.line),
        sides: const {AxisDirection.up},
        radius: BorderRadius.circular(12),
        minHeight: 58,
        padding: EdgeInsets.symmetric(horizontal: expanded ? 8 : 4),
        child: Row(
          mainAxisAlignment: expanded
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          spacing: 8,
          children: [
            Avatar(name: name),
            if (expanded)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bold,
                    ),
                    Text(
                      l10n.personalWorkspace,
                      style: TextStyle(color: colors.muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
