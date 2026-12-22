import 'package:flutter/widgets.dart';

/// Motion tokens. See `docs/design_system.md` §6.
///
/// Read them with `context.motion`, which returns [reduced] when the user has
/// asked the device to reduce motion.
@immutable
final class AppMotion {
  const new _({
    required this.isReduced,
    required this.micro,
    required this.short,
    required this.medium,
    required this.long,
    required this.celebration,
    required this.crossfade,
    required this.stagger,
  });

  factory of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? reduced : full;

  static const full = AppMotion._(
    isReduced: false,
    micro: Duration(milliseconds: 100),
    short: Duration(milliseconds: 180),
    medium: Duration(milliseconds: 280),
    long: Duration(milliseconds: 420),
    celebration: Duration(milliseconds: 900),
    crossfade: Duration(milliseconds: 280),
    stagger: Duration(milliseconds: 40),
  );

  /// Movement is instant. Only short crossfades remain.
  static const reduced = AppMotion._(
    isReduced: true,
    micro: Duration.zero,
    short: Duration.zero,
    medium: Duration.zero,
    long: Duration.zero,
    celebration: Duration.zero,
    crossfade: Duration(milliseconds: 150),
    stagger: Duration.zero,
  );

  /// Most transitions.
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// Elements that appear.
  static const Curve enter = Cubic(0, 0, 0, 1);

  /// Elements that leave.
  static const Curve exit = Cubic(0.3, 0, 1, 1);

  /// A small overshoot, for a check or a badge that pops in.
  static const Curve pop = Cubic(0.34, 1.36, 0.64, 1);

  final bool isReduced;

  /// Press feedback.
  final Duration micro;

  /// Toggles and selections.
  final Duration short;

  /// State changes and entrances.
  final Duration medium;

  /// Progress and chart entrances.
  final Duration long;

  /// Milestones and badge reveals.
  final Duration celebration;

  /// Pure opacity changes, which stay visible with reduced motion.
  final Duration crossfade;

  /// The delay between neighbouring items that enter together.
  final Duration stagger;
}
