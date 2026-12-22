import 'dart:math';

import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show NumberFormat;

String _percent(BuildContext context, double value) =>
    NumberFormat.percentPattern(
      Localizations.maybeLocaleOf(context)?.toLanguageTag(),
    ).format(value);

/// The signature ring. It fills when it appears and sweeps to each new value.
class ProgressRing extends StatelessWidget {
  const new({
    required this.value,
    this.size = 120,
    this.stroke = 12,
    this.color,
    this.center,
    this.semanticLabel,
    super.key,
  }) : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  /// From 0 to 1.
  final double value;
  final double size;
  final double stroke;

  /// Defaults to the brand colour.
  final Color? color;
  final Widget? center;

  /// What the ring measures. The percentage is added to it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      value: _percent(context, value),
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: context.motion.long,
          curve: AppMotion.standard,
          builder: (context, animated, child) => CustomPaint(
            painter: _RingPainter(
              value: animated,
              stroke: stroke,
              track: colors.progressTrack,
              fill: color ?? colors.progressFill,
            ),
            child: child,
          ),
          child: SizedBox.square(
            dimension: size,
            child: Center(child: center),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new({
    required this.value,
    required this.stroke,
    required this.track,
    required this.fill,
  });

  final double value;
  final double stroke;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, paint..color = track);
    if (value <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * value,
      false,
      paint..color = fill,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.stroke != stroke ||
      old.track != track ||
      old.fill != fill;
}

/// A straight progress bar with the same behaviour as [ProgressRing].
class ProgressBar extends StatelessWidget {
  const new({
    required this.value,
    this.height = 8,
    this.color,
    this.semanticLabel,
    super.key,
  }) : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  /// From 0 to 1.
  final double value;
  final double height;

  /// Defaults to the brand colour.
  final Color? color;

  /// What the bar measures. The percentage is added to it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      value: _percent(context, value),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: AppRadii.pill,
          child: ColoredBox(
            color: colors.progressTrack,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: context.motion.long,
              curve: AppMotion.standard,
              builder: (context, animated, child) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: animated,
                child: child,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color ?? colors.progressFill,
                  borderRadius: AppRadii.pill,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
