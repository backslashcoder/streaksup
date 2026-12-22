import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';

/// The brand ring closing, shown while the app decides where to go.
class SplashPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xl,
          children: [
            ExcludeSemantics(
              child: ProgressRing(
                value: 1,
                size: 112,
                color: context.colors.primaryVivid,
                center: Icon(
                  AppIcons.flameFill,
                  size: 48,
                  color: context.colors.primaryVivid,
                ),
              ),
            ),
            Text(context.l10n.appTitle, style: AppTypography.headlineLarge),
          ],
        ),
      ),
    );
  }
}
