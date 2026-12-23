import 'package:design_system/src/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// What the pointer is doing to a [Tappable].
typedef TapStates = ({bool hovered, bool pressed});

/// Makes [builder]'s widget act as a button: pointer, keyboard, focus ring
/// and semantics.
class Tappable extends StatefulWidget {
  const new({
    required this.onTap,
    required this.builder,
    this.radius = 12,
    this.label,
    this.selected,
    this.toggled,
    this.focusColor,
    super.key,
  });

  /// Null disables the button.
  final VoidCallback? onTap;

  final Widget Function(BuildContext context, TapStates states) builder;

  /// The corner radius of the content, for the focus ring.
  final double radius;

  /// Replaces the text of the content for screen readers.
  final String? label;

  final bool? selected;
  final bool? toggled;

  /// The colour of the focus ring. The ink colour if null.
  final Color? focusColor;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final enabled = onTap != null;
    var content = widget.builder(context, (
      hovered: enabled && _hovered,
      pressed: enabled && _pressed,
    ));
    if (widget.label != null) content = ExcludeSemantics(child: content);
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.label,
      selected: widget.selected,
      toggled: widget.toggled,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => onTap?.call(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          child: CustomPaint(
            foregroundPainter: _focused
                ? _FocusRing(
                    color: widget.focusColor ?? context.colors.ink,
                    radius: widget.radius,
                  )
                : null,
            child: content,
          ),
        ),
      ),
    );
  }
}

/// A 2 px line, 2 px outside the button.
class _FocusRing extends CustomPainter {
  const new({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      (Offset.zero & size).inflate(3),
      Radius.circular(radius + 3),
    ),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );

  @override
  bool shouldRepaint(_FocusRing oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Fades to a new [color], as the buttons do when hovered.
class ColorFade extends StatelessWidget {
  const new({required this.color, required this.builder, super.key});

  final Color color;
  final Widget Function(Color color) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: context.motion(const Duration(milliseconds: 150)),
    curve: const Cubic(.4, 0, .2, 1),
    builder: (context, value, _) => builder(value!),
  );
}
