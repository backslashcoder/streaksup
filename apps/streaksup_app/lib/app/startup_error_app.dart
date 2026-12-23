import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/shell/message_page.dart';
import 'package:streaksup_app/app/system_bars.dart';

/// Shown instead of the app when it cannot start, so that the user never
/// faces a blank screen.
class StartupErrorApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appTitle,
    theme: AppTheme.light(),
    localizationsDelegates: localizationsDelegates,
    supportedLocales: supportedLocales,
    builder: systemBarsBuilder,
    home: Builder(
      builder: (context) => MessagePage(
        title: context.l10n.startupErrorTitle,
        body: context.l10n.startupErrorBody,
      ),
    ),
  );
}
