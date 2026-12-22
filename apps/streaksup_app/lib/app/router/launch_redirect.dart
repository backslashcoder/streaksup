import 'package:streaksup_app/app/launch/launch_controller.dart';
import 'package:streaksup_app/app/router/routes.dart';

/// Where to go instead of [location] at this [stage], or null to stay.
String? launchRedirect(LaunchStage stage, String location) {
  final target = switch (stage) {
    LaunchStage.splash => Routes.splash,
    LaunchStage.onboarding => Routes.onboarding,
    LaunchStage.ready => switch (location) {
      Routes.splash || Routes.onboarding => Routes.today,
      _ => location,
    },
  };
  return target == location ? null : target;
}
