import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// A grey shape that stands in for content while it loads. Put it inside a
/// [LoadingState].
class Skeleton extends StatelessWidget {
  const new({
    required this.height,
    this.width,
    this.borderRadius = AppRadii.sm,
    super.key,
  });

  const new circle({required double size, super.key})
    : width = size,
      height = size,
      borderRadius = AppRadii.pill;

  /// Null fills the available width.
  final double? width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.progressTrack,
        borderRadius: borderRadius,
      ),
    );
  }
}

/// Pulses the [Skeleton]s below it gently and tells screen readers that the
/// screen is loading. With reduced motion the shapes stay still.
class LoadingState extends StatefulWidget {
  const new({required this.semanticLabel, required this.child, super.key});

  /// A list of placeholders shaped like habit tiles.
  new tiles({required this.semanticLabel, int count = 4, super.key})
    : child = _TileSkeletons(count: count);

  /// Such as "Loading".
  final String semanticLabel;
  final Widget child;

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<double> _opacity = _controller
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(Tween(begin: 1, end: 0.5));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.isReduced) {
      _controller
        ..stop()
        ..value = 0;
    } else {
      _controller
        ..duration = motion.celebration
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: true,
      excludeSemantics: true,
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}

class _TileSkeletons extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadii.lg,
              border: Border.all(color: colors.border),
            ),
            child: const Row(
              spacing: AppSpacing.sm,
              children: [
                Skeleton(width: 44, height: 44, borderRadius: AppRadii.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: [
                      Skeleton(width: 140, height: 14),
                      Skeleton(width: 80, height: 10),
                    ],
                  ),
                ),
                Skeleton.circle(size: 32),
              ],
            ),
          ),
      ],
    );
  }
}
