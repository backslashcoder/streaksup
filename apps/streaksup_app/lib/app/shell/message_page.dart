import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// A full page with one message.
class MessagePage extends StatelessWidget {
  const new({required this.title, required this.body, this.action, super.key});

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.paper,
    textStyle: AppTypography.body.copyWith(color: context.colors.ink),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Brand(),
            const SizedBox(height: 32),
            AppText(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.display(30, height: 1.2, tracking: -.025),
              isHeader: true,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.bodyRelaxed.copyWith(
                color: context.colors.muted,
              ),
            ),
            if (action case final action?) ...[
              const SizedBox(height: 24),
              action,
            ],
          ],
        ),
      ),
    ),
  );
}
