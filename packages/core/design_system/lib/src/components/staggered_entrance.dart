import 'dart:math';

import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:flutter/widgets.dart';

/// Fades [child] in while it rises a little, once, when it first appears.
///
/// Neighbours enter one after another according to [index]. From the sixth
/// on they enter together, so a long list never keeps the user waiting.
class StaggeredEntrance extends StatelessWidget {
  const new({required this.child, this.index = 0, super.key});

  static const _maxSteps = 5;
  static const _distance = 8.0;

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final delay = motion.stagger * min(index, _maxSteps);
    // With reduced motion only the fade is left.
    final length = motion.isReduced ? motion.crossfade : motion.medium;
    final total = delay + length;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.enter,
      ),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, motion.isReduced ? 0 : _distance * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
