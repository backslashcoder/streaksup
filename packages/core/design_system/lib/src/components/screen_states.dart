import 'package:design_system/src/components/buttons.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';

/// Shown when a screen has nothing to show yet, with a way forward.
class EmptyState extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    this.icon = AppIcons.sparkle,
    this.illustration,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'Set actionLabel and onAction together',
       );

  final String title;
  final String body;
  final IconData icon;

  /// Replaces the icon.
  final Widget? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Message(
      illustration:
          illustration ??
          _IconDisc(
            icon: icon,
            background: colors.primaryContainer,
            foreground: colors.onPrimaryContainer,
          ),
      title: title,
      body: body,
      action: actionLabel == null
          ? null
          : PrimaryButton(
              label: actionLabel!,
              onPressed: onAction,
              expand: false,
            ),
    );
  }
}

/// Shown when a screen could not load, with a way to try again.
class ErrorState extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    this.icon = AppIcons.warning,
    this.retryLabel,
    this.onRetry,
    super.key,
  }) : assert(
         (retryLabel == null) == (onRetry == null),
         'Set retryLabel and onRetry together',
       );

  final String title;
  final String body;
  final IconData icon;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return _Message(
      illustration: _IconDisc(
        icon: icon,
        background: colors.surfaceSunken,
        foreground: colors.error,
      ),
      title: title,
      body: body,
      action: retryLabel == null
          ? null
          : SecondaryButton(
              label: retryLabel!,
              onPressed: onRetry,
              expand: false,
            ),
    );
  }
}

class _IconDisc extends StatelessWidget {
  const new({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(color: background, borderRadius: AppRadii.pill),
      child: Icon(icon, size: 32, color: foreground),
    );
  }
}

class _Message extends StatelessWidget {
  const new({
    required this.illustration,
    required this.title,
    required this.body,
    required this.action,
  });

  final Widget illustration;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: illustration),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                textAlign: TextAlign.center,
                style: AppTypography.bodyLarge.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
