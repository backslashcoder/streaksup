import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';

/// Stands in for a screen that is not built yet, and says so.
class PlaceholderPage extends StatelessWidget {
  const new({required this.title, required this.phase, this.child, super.key});

  final String title;

  /// The roadmap phase that builds the real screen.
  final int phase;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xl,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(title, style: AppTypography.headlineLarge),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.placeholderBody(phase),
            style: AppTypography.bodyLarge.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          if (child case final child?) ...[
            const SizedBox(height: AppSpacing.xxl),
            child,
          ],
        ],
      ),
    );
  }
}
