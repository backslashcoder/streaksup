import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/app_router.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:streaksup_app/app/system_bars.dart';
import 'package:tracking/tracking.dart';

class App extends StatelessWidget {
  const new({
    required this.composition,
    this.initialLocation = Routes.overview,
    super.key,
  });

  final AppComposition composition;
  final String initialLocation;

  @override
  Widget build(BuildContext context) =>
      composition.provide(child: _AppView(initialLocation));
}

class _AppView extends StatefulWidget {
  const new(this.initialLocation);

  final String initialLocation;

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  late final GoRouter _router = createAppRouter(
    initialLocation: widget.initialLocation,
  );
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<TrackingCubit>().refreshToday(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => context.l10n.appTitle,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: switch (context.watch<ThemeCubit>().state) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
    },
    themeAnimationDuration: Duration.zero,
    localizationsDelegates: localizationsDelegates,
    supportedLocales: supportedLocales,
    builder: (context, child) =>
        systemBarsBuilder(context, ToastHost(child: child!)),
    routerConfig: _router,
  );
}
