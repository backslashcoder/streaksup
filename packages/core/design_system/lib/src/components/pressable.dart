import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:flutter/material.dart';

/// Makes [child] a button: it shrinks slightly while pressed, shows a ring
/// when focused from a keyboard, and is announced as a button.
class Pressable extends StatefulWidget {
  const new({
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.pressedScale = 0.98,
    this.borderRadius = AppRadii.md,
    this.semanticLabel,
    this.selected,
    super.key,
  });

  /// Null disables the button.
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget child;
  final double pressedScale;

  /// The shape of the focus ring.
  final BorderRadius borderRadius;

  /// Replaces what a screen reader would read from [child].
  final String? semanticLabel;

  /// For a button that is one option among several.
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.onPressed,
      onLongPress: enabled ? widget.onLongPress : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          onLongPress: enabled ? widget.onLongPress : null,
          child: AnimatedScale(
            scale: _pressed ? widget.pressedScale : 1,
            duration: context.motion.micro,
            curve: AppMotion.standard,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                border: _focused
                    ? Border.all(color: context.colors.secondary, width: 2)
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
