import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';

/// Shown instead of the app when startup fails, so the user never faces a
/// blank screen.
class StartupErrorApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      home: const _StartupErrorPage(),
    );
  }
}

class _StartupErrorPage extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                Text(
                  context.l10n.startupErrorTitle,
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.l10n.startupErrorBody,
                  style: text.bodyLarge?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
