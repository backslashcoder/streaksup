import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:flutter/material.dart';

enum AchievementTier {
  bronze,
  silver,
  gold;

  Color _color(AppColors colors) => switch (this) {
    bronze => colors.bronze,
    silver => colors.silver,
    gold => colors.accent,
  };
}

/// A medal. While locked it is a grey silhouette with a lock. When [locked]
/// turns false, the medal pops in with a single pulse of light.
class AchievementBadge extends StatefulWidget {
  const new({
    required this.icon,
    required this.tier,
    required this.semanticLabel,
    this.locked = false,
    this.size = 72,
    super.key,
  });

  final IconData icon;
  final AchievementTier tier;

  /// The achievement and its state, such as "Perfect Day, locked".
  final String semanticLabel;
  final bool locked;
  final double size;

  @override
  State<AchievementBadge> createState() => _AchievementBadgeState();
}

class _AchievementBadgeState extends State<AchievementBadge>
    with SingleTickerProviderStateMixin {
  static const _shape = StarBorder(
    points: 12,
    innerRadiusRatio: 0.88,
    pointRounding: 0.6,
    valleyRounding: 0.4,
  );

  late final AnimationController _reveal = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _scale = Tween<double>(begin: 0.8, end: 1)
      .animate(
        CurvedAnimation(
          parent: _reveal,
          curve: const Interval(0, 0.45, curve: AppMotion.pop),
        ),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reveal.duration = context.motion.celebration;
  }

  @override
  void didUpdateWidget(AchievementBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locked && !widget.locked) _reveal.forward(from: 0);
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tierColor = widget.tier._color(colors);
    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _reveal,
          builder: (context, child) {
            // Rises and fades once: zero at both ends.
            final glow = 4 * _reveal.value * (1 - _reveal.value);
            return DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: glow == 0
                    ? null
                    : [
                        BoxShadow(
                          color: tierColor.withValues(alpha: 0.5 * glow),
                          blurRadius: widget.size * 0.4 * glow,
                        ),
                      ],
              ),
              child: Transform.scale(scale: _scale.value, child: child),
            );
          },
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: ShapeDecoration(
              color: widget.locked ? colors.progressTrack : tierColor,
              shape: _shape,
            ),
            child: Icon(
              widget.locked ? AppIcons.lock : widget.icon,
              size: widget.size * 0.42,
              color: widget.locked ? colors.textSecondary : colors.onAccent,
            ),
          ),
        ),
      ),
    );
  }
}
