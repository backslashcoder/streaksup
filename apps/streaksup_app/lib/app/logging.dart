import 'dart:developer' as developer;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Writes to the developer console. Crash reporting joins it in Phase 8.
final class DeveloperLogger implements AppLogger {
  const new();

  @override
  void info(String message) => developer.log(message, name: 'streaksup');

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    developer.log(
      message,
      name: 'streaksup',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    // developer.log is invisible in logcat, so repeat errors in debug builds.
    if (kDebugMode) debugPrint('[streaksup] $message: $error');
  }
}

/// Logs every error that a Cubit reports.
final class LoggingBlocObserver extends BlocObserver {
  const new(this._logger);

  final AppLogger _logger;

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _logger.error('${bloc.runtimeType}', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
