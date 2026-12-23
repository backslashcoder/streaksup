/// Every path in the app. The full map is in `docs/modules.md`.
abstract final class Routes {
  static const overview = '/';
  static const habits = '/habits';
  static const calendar = '/calendar';
  static const analytics = '/analytics';
  static const challenges = '/challenges';
  static const achievements = '/achievements';
  static const settings = '/settings';
  static const auth = '/auth/:mode';

  static String habit(String id) => '$habits/${Uri.encodeComponent(id)}';
  static String authMode(String mode) => '/auth/$mode';
}
