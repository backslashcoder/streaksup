/// Logging port. The app supplies the implementation.
abstract interface class AppLogger {
  void info(String message);

  void error(String message, {Object? error, StackTrace? stackTrace});
}
