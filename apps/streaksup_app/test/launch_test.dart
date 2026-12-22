import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:streaksup_app/app/launch/launch_controller.dart';
import 'package:streaksup_app/app/launch/onboarding_store.dart';
import 'package:streaksup_app/app/router/launch_redirect.dart';
import 'package:streaksup_app/app/router/routes.dart';

final class _RecordingLogger implements AppLogger {
  final List<String> errors = [];

  @override
  void info(String message) {}

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) =>
      errors.add(message);
}

final class _BrokenPreferences extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  @override
  Future<bool?> getBool(String key, SharedPreferencesOptions options) =>
      throw StateError('broken');

  @override
  Future<bool> setBool(
    String key,
    bool value,
    SharedPreferencesOptions options,
  ) => throw StateError('broken');
}

void main() {
  group('launchRedirect', () {
    for (final (stage, location, expected) in [
      (LaunchStage.splash, Routes.splash, null),
      (LaunchStage.splash, Routes.habits, Routes.splash),
      (LaunchStage.onboarding, Routes.splash, Routes.onboarding),
      (LaunchStage.onboarding, Routes.today, Routes.onboarding),
      (LaunchStage.onboarding, Routes.onboarding, null),
      (LaunchStage.ready, Routes.splash, Routes.today),
      (LaunchStage.ready, Routes.onboarding, Routes.today),
      (LaunchStage.ready, Routes.habits, null),
    ]) {
      test('${stage.name} at $location gives ${expected ?? 'no change'}', () {
        expect(launchRedirect(stage, location), expected);
      });
    }
  });

  group('LaunchController', () {
    late _RecordingLogger logger;
    late OnboardingStore store;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      logger = _RecordingLogger();
      store = OnboardingStore(SharedPreferencesAsync());
    });

    LaunchController create(OnboardingStore store) {
      final controller = LaunchController(onboarding: store, logger: logger);
      addTearDown(controller.dispose);
      return controller;
    }

    test('shows the onboarding once', () async {
      final first = create(store);
      expect(first.stage, LaunchStage.splash);
      await first.start();
      expect(first.stage, LaunchStage.onboarding);
      await first.completeOnboarding();
      expect(first.stage, LaunchStage.ready);

      final second = create(store);
      await second.start();
      expect(second.stage, LaunchStage.ready);
    });

    test('still lets the user in when storage fails', () async {
      SharedPreferencesAsyncPlatform.instance = _BrokenPreferences();
      final controller = create(OnboardingStore(SharedPreferencesAsync()));
      await controller.start();
      expect(controller.stage, LaunchStage.onboarding);
      await controller.completeOnboarding();
      expect(controller.stage, LaunchStage.ready);
      expect(logger.errors, hasLength(2));
    });
  });
}
