import 'package:app_core/app_core.dart';

/// Schedules notifications on this device.
abstract interface class LocalNotificationService {
  /// Prepares the service. Call this once, before any other method.
  Future<void> initialize();

  /// Asks the user for permission. Returns whether it was granted.
  Future<bool> requestPermission();

  /// Shows a notification every [weekday] at [time], in the device's time
  /// zone. Replaces any notification already scheduled with the same [id].
  Future<void> scheduleWeekly({
    required int id,
    required Weekday weekday,
    required LocalTimeOfDay time,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}
