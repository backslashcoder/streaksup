import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:streaksup_app/app/launch/onboarding_store.dart';

/// How far the app is in getting from its icon to the first tab.
enum LaunchStage { splash, onboarding, ready }

/// Moves the app through its [LaunchStage]s. The router listens to it.
final class LaunchController extends ChangeNotifier {
  new({required this._onboarding, required this._logger});

  /// The splash stays at least this long, so that it never flickers.
  static const minimumSplash = Duration(milliseconds: 600);

  final OnboardingStore _onboarding;
  final AppLogger _logger;

  LaunchStage _stage = LaunchStage.splash;
  bool _disposed = false;

  LaunchStage get stage => _stage;

  /// Leaves the splash for the onboarding, or for the app if the user has
  /// seen the onboarding.
  Future<void> start() async {
    final (_, seen) = await (
      Future<void>.delayed(minimumSplash),
      _onboardingSeen(),
    ).wait;
    _moveTo(seen ? LaunchStage.ready : LaunchStage.onboarding);
  }

  /// Leaves the onboarding for good.
  Future<void> completeOnboarding() async {
    // The user moves on even if saving fails. They then see the pages again
    // at the next start.
    _moveTo(LaunchStage.ready);
    try {
      await _onboarding.markSeen();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not save the onboarding flag',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<bool> _onboardingSeen() async {
    try {
      return await _onboarding.isSeen();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'Could not read the onboarding flag',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  void _moveTo(LaunchStage stage) {
    if (_disposed || _stage == stage) return;
    _stage = stage;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
