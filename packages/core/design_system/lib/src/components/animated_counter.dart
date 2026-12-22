import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// A whole number whose digits roll when it changes: up for an increase, down
/// for a decrease. Only the digits that change move.
class AnimatedCounter extends StatefulWidget {
  const new({required this.value, this.style, this.duration, super.key});

  final int value;
  final TextStyle? style;

  /// Defaults to the medium motion token.
  final Duration? duration;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> {
  bool _increasing = true;

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _increasing = widget.value > oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final duration = motion.isReduced
        ? Duration.zero
        : widget.duration ?? motion.medium;
    final text = NumberFormat.decimalPattern(
      Localizations.maybeLocaleOf(context)?.toLanguageTag(),
    ).format(widget.value);
    final style = DefaultTextStyle.of(context).style
        .merge(widget.style)
        .copyWith(fontFeatures: AppTypography.tabularFigures);

    return Semantics(
      label: text,
      excludeSemantics: true,
      // Shrinks a number that is too wide, since it cannot wrap.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            for (final (index, character) in text.characters.indexed)
              _RollingCharacter(
                // Counted from the right, so 9 to 10 keeps the units in place.
                key: ValueKey(text.length - index),
                character: character,
                style: style,
                duration: duration,
                increasing: _increasing,
              ),
          ],
        ),
      ),
    );
  }
}

class _RollingCharacter extends StatelessWidget {
  const new({
    required this.character,
    required this.style,
    required this.duration,
    required this.increasing,
    super.key,
  });

  final String character;
  final TextStyle style;
  final Duration duration;
  final bool increasing;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: AppMotion.standard,
        // Runs backwards, so the flipped curve matches the incoming digit.
        switchOutCurve: AppMotion.standard.flipped,
        transitionBuilder: (child, animation) {
          final incoming = child.key == ValueKey(character);
          final fromBelow = incoming == increasing;
          return SlideTransition(
            position: Tween(
              begin: Offset(0, fromBelow ? 1 : -1),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(character, key: ValueKey(character), style: style),
      ),
    );
  }
}
