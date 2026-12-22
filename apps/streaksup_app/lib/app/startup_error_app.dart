import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/system_bars.dart';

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
      builder: systemBarsBuilder,
      home: const _StartupErrorPage(),
    );
  }
}

class _StartupErrorPage extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ErrorState(
          title: context.l10n.startupErrorTitle,
          body: context.l10n.startupErrorBody,
        ),
      ),
    );
  }
}
