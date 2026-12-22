import 'dart:async';
import 'dart:math';

import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/habit_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The round check that completes a habit.
///
/// The circle fills, the mark draws itself and the whole pops slightly. Undo
/// plays the same backwards, without the pop.
class CompletionCheck extends StatefulWidget {
  const new({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.color = HabitColor.ember,
    this.size = 32,
    super.key,
  });

  final bool value;

  /// Null shows the state but does not allow a change.
  final ValueChanged<bool>? onChanged;

  /// What is being completed. "Checked" or "not checked" is added to it.
  final String semanticLabel;
  final HabitColor color;

  /// The diameter of the circle. The touch target is always at least 48.
  final double size;

  @override
  State<CompletionCheck> createState() => _CompletionCheckState();
}

class _CompletionCheckState extends State<CompletionCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motion.short * 2;
  }

  @override
  void didUpdateWidget(CompletionCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      unawaited(widget.value ? _controller.forward() : _controller.reverse());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    unawaited(HapticFeedback.lightImpact());
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final colors = context.colors;
    final swatch = widget.color.of(context);
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      checked: widget.value,
      enabled: enabled,
      child: FocusableActionDetector(
        enabled: enabled,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: Builder(
          builder: (context) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _toggle : null,
            child: Container(
              width: max(48, widget.size),
              height: max(48, widget.size),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: AppRadii.pill,
                border: Focus.of(context).hasPrimaryFocus
                    ? Border.all(color: colors.secondary, width: 2)
                    : null,
              ),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => Transform.scale(
                    scale: _scale,
                    child: CustomPaint(
                      size: Size.square(widget.size),
                      painter: _CheckPainter(
                        progress: _controller.value,
                        fill: swatch.base,
                        mark: swatch.onBase,
                        outline: enabled
                            ? colors.textSecondary
                            : colors.textDisabled,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double get _scale {
    if (_controller.status != AnimationStatus.forward) return 1;
    final t = const Interval(0.4, 1).transform(_controller.value);
    return 1 + 0.06 * sin(pi * t);
  }
}

class _CheckPainter extends CustomPainter {
  const new({
    required this.progress,
    required this.fill,
    required this.mark,
    required this.outline,
  });

  /// The first half fills the circle; the second half draws the mark.
  final double progress;
  final Color fill;
  final Color mark;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final filled = const Interval(
      0,
      0.5,
      curve: AppMotion.standard,
    ).transform(progress);
    final drawn = const Interval(
      0.5,
      1,
      curve: AppMotion.standard,
    ).transform(progress);

    if (filled < 1) {
      canvas.drawCircle(
        center,
        radius - 1,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = outline,
      );
    }
    if (filled > 0) {
      canvas.drawCircle(center, radius * filled, Paint()..color = fill);
    }
    if (drawn > 0) {
      final path = Path()
        ..moveTo(size.width * 0.29, size.height * 0.52)
        ..lineTo(size.width * 0.44, size.height * 0.67)
        ..lineTo(size.width * 0.72, size.height * 0.36);
      final metric = path.computeMetrics().single;
      canvas.drawPath(
        metric.extractPath(0, metric.length * drawn),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = mark,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress ||
      old.fill != fill ||
      old.mark != mark ||
      old.outline != outline;
}
