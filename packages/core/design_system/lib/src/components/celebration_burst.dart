import 'dart:math';

import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:flutter/widgets.dart';

/// Throws a few sparks outwards from [child] each time [trigger] changes, for
/// a streak milestone. Does nothing with reduced motion.
class CelebrationBurst extends StatefulWidget {
  const new({required this.trigger, required this.child, super.key});

  /// Change this value to play the burst. It does not play on first display.
  final Object? trigger;
  final Widget child;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(CelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    final motion = context.motion;
    if (oldWidget.trigger != widget.trigger && !motion.isReduced) {
      _controller
        ..duration = motion.celebration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      foregroundPainter: _BurstPainter(_controller, [
        colors.primaryVivid,
        colors.accent,
      ]),
      child: widget.child,
    );
  }
}

class _BurstPainter extends CustomPainter {
  new(this._animation, this._colors) : super(repaint: _animation);

  static const _count = 10;

  final Animation<double> _animation;
  final List<Color> _colors;

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animation.value;
    if (t == 1) return;
    final center = size.center(Offset.zero);
    final travelled = AppMotion.enter.transform(t);
    for (var i = 0; i < _count; i++) {
      final angle = 2 * pi * i / _count - pi / 2;
      // Alternate the reach and size, so the burst does not look mechanical.
      final far = i.isEven;
      final start = size.shortestSide * 0.4;
      final reach = size.shortestSide * (far ? 0.9 : 0.65);
      final color = _colors[i % _colors.length];
      canvas.drawCircle(
        center +
            Offset.fromDirection(angle, start + (reach - start) * travelled),
        (far ? 3.5 : 2.5) * (1 - t),
        Paint()..color = color.withValues(alpha: 1 - t * t),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old._colors != _colors;
}
