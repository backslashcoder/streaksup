import 'package:design_system/src/components/buttons.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';

/// The title of a section, with an optional action beside it.
class SectionHeader extends StatelessWidget {
  const new({required this.title, this.actionLabel, this.onAction, super.key})
    : assert(
        (actionLabel == null) == (onAction == null),
        'Set actionLabel and onAction together',
      );

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppTypography.titleMedium),
            ),
          ),
          if (actionLabel != null)
            AppTextButton(label: actionLabel!, onPressed: onAction),
        ],
      ),
    );
  }
}
