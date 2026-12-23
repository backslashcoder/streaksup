import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:streaksup_app/app/app.dart';
import 'package:streaksup_app/app/app_config.dart';
import 'package:streaksup_app/app/composition/app_composition.dart';
import 'package:streaksup_app/app/logging.dart';
import 'package:streaksup_app/app/startup_error_app.dart';

/// Starts the app. Error hooks come first, so that nothing fails unseen.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Addresses such as /habits instead of /#/habits.
  usePathUrlStrategy();
  const logger = DeveloperLogger();
  _installErrorHooks(logger);
  registerFontLicenses();

  try {
    final composition = await AppComposition.create(
      config: AppConfig.fromEnvironment(),
      logger: logger,
    );
    runApp(App(composition: composition));
  } on Object catch (error, stackTrace) {
    logger.error('Startup failed', error: error, stackTrace: stackTrace);
    runApp(const StartupErrorApp());
  }
}

void _installErrorHooks(AppLogger logger) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logger.error(
      'Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    return true;
  };
  Bloc.observer = LoggingBlocObserver(logger);
}
