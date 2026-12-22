import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_elevation.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// A surface that groups related content.
class AppCard extends StatelessWidget {
  /// Sits flat on the background, with a border.
  const new({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  }) : _raised = false;

  /// Lifts off the background, for the most important card on a screen.
  const new raised({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  }) : _raised = true;

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool _raised;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: _raised ? colors.surfaceElevated : colors.surface,
        borderRadius: AppRadii.lg,
        border: Border.all(color: _raised ? colors.highlight : colors.border),
        boxShadow: _raised ? AppElevation.e2.shadows(context) : null,
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return card;
    return Pressable(onPressed: onTap, borderRadius: AppRadii.lg, child: card);
  }
}
