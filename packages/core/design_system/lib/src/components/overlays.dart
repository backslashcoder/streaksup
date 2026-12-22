import 'package:design_system/src/components/buttons.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_elevation.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// Asks the user to confirm an action. Show it with [show].
class ConfirmationDialog extends StatelessWidget {
  const new({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    this.destructive = false,
    super.key,
  });

  final String title;
  final String body;

  /// Name the action, such as "Delete habit", rather than "OK".
  final String confirmLabel;
  final String cancelLabel;

  /// Whether the action destroys data.
  final bool destructive;

  /// Shows the dialog. Returns whether the user confirmed.
  Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(context: context, builder: (_) => this) ?? false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    void confirm() => Navigator.pop(context, true);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: AppRadii.xl,
          border: Border.all(color: colors.highlight),
          boxShadow: AppElevation.e3.shadows(context),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: AppTypography.titleLarge),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                body,
                style: AppTypography.bodyLarge.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (destructive)
                PrimaryButton.destructive(
                  label: confirmLabel,
                  onPressed: confirm,
                )
              else
                PrimaryButton(label: confirmLabel, onPressed: confirm),
              const SizedBox(height: AppSpacing.xs),
              SecondaryButton(
                label: cancelLabel,
                onPressed: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a sheet from the bottom. It grows with its content up to the full
/// height, scrolls beyond that, and moves above the keyboard.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: MediaQuery.viewInsetsOf(context),
    child: SingleChildScrollView(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: AppTypography.titleLarge),
              ),
              const SizedBox(height: AppSpacing.md),
              builder(context),
            ],
          ),
        ),
      ),
    ),
  ),
);

enum AppSnackBarKind { info, success, error }

/// Shows a short message above the bottom of the screen. It replaces any
/// message that is already there.
void showAppSnackBar(
  BuildContext context, {
  required String message,
  AppSnackBarKind kind = AppSnackBarKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  assert(
    (actionLabel == null) == (onAction == null),
    'Set actionLabel and onAction together',
  );
  final colors = context.colors;
  final (icon, iconColor) = switch (kind) {
    AppSnackBarKind.info => (AppIcons.info, colors.textSecondary),
    AppSnackBarKind.success => (AppIcons.successFill, colors.success),
    AppSnackBarKind.error => (AppIcons.warningFill, colors.error),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surfaceElevated,
        elevation: 4,
        margin: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.md,
          side: BorderSide(color: colors.border),
        ),
        // Otherwise a message with an action would stay until dismissed.
        persist: false,
        content: Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(icon, size: 20, color: iconColor),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: colors.primary,
                onPressed: onAction!,
              ),
      ),
    );
}
