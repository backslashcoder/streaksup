import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/app_router.dart';

class App extends StatefulWidget {
  const new({required this.composition, super.key});

  final AppComposition composition;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => widget.composition.profile.createThemeCubit(),
      child: BlocBuilder<ThemeCubit, ThemePreference>(
        builder: (context, preference) => MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: switch (preference) {
            ThemePreference.system => ThemeMode.system,
            ThemePreference.light => ThemeMode.light,
            ThemePreference.dark => ThemeMode.dark,
          },
          localizationsDelegates: localizationsDelegates,
          supportedLocales: supportedLocales,
          routerConfig: _router,
        ),
      ),
    );
  }
}
