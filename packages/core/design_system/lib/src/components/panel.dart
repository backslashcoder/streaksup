import 'package:design_system/src/foundation/app_text.dart';
import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_shadows.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:design_system/src/tokens/breakpoint.dart';
import 'package:flutter/widgets.dart';

/// The white card that holds almost everything.
class Panel extends StatelessWidget {
  const new({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.shadows,
    super.key,
  });

  final Widget child;
  final EdgeInsets padding;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) => Box(
    color: context.colors.panel,
    border: BorderSide(color: context.colors.line),
    radius: BorderRadius.circular(20),
    shadows: shadows ?? AppShadows.panel,
    padding: padding,
    child: child,
  );
}

/// A [Panel] with a heading and, on the right, an optional [action].
class Section extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.description,
    this.action,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = context.isAtLeast(Breakpoint.sm) ? 24.0 : 20.0;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 20, inset, 0),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    AppText(
                      title,
                      style: AppTypography.heading.copyWith(
                        color: context.colors.ink,
                      ),
                      isHeader: true,
                    ),
                    if (description case final description?)
                      Text(
                        description,
                        style: AppTypography.body.copyWith(
                          color: context.colors.muted,
                        ),
                      ),
                  ],
                ),
                ?action,
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// The large title of a page and, on the right, an optional [action].
class PageHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.description,
    this.eyebrow,
    this.action,
    super.key,
  });

  final String title;
  final String description;

  /// The small line above the title. The title is larger with it.
  final String? eyebrow;

  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final wide = context.isAtLeast(Breakpoint.sm);
    final colors = context.colors;
    final size = switch ((eyebrow != null, wide)) {
      (true, true) => 39.0,
      (true, false) => 31.0,
      (false, true) => 36.0,
      (false, false) => 30.0,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 16,
        runSpacing: 16,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow case final eyebrow?) ...[
                // The line that holds the eyebrow is taller than its text.
                const SizedBox(height: 7),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const Dot(color: AppPalette.dateDot, size: 6),
                    Flexible(
                      child: AppText(
                        eyebrow,
                        style: AppTypography.caps.copyWith(
                          letterSpacing: 12 * .13,
                          color: colors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              AppText(
                title,
                style: AppTypography.display(
                  size,
                  height: 1.25,
                  tracking: -.055,
                ).copyWith(color: colors.ink),
                isHeader: true,
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: AppTypography.bodyRelaxed.copyWith(color: colors.muted),
              ),
            ],
          ),
          ?action,
        ],
      ),
    );
  }
}

/// The text shown where a list has nothing to list.
class EmptyText extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.body.copyWith(color: context.colors.muted),
    ),
  );
}

/// An icon on a pastel tile.
class IconTile extends StatelessWidget {
  const new(
    this.icon, {
    required this.tone,
    this.size = 40,
    this.iconSize = 20,
    this.radius = 12,
    super.key,
  });

  const new large(this.icon, {required this.tone, super.key})
    : size = 48,
      iconSize = 23,
      radius = 12;

  final AppIcons icon;
  final AppTone tone;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) => Box(
    color: tone.background,
    radius: BorderRadius.circular(radius),
    width: size,
    height: size,
    child: Center(
      child: AppIcon(icon, size: iconSize, color: tone.foreground),
    ),
  );
}

/// A small filled circle.
class Dot extends StatelessWidget {
  const new({required this.color, required this.size, super.key});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Box(
    color: color,
    radius: BorderRadius.circular(size / 2),
    width: size,
    height: size,
  );
}

/// A small label on a soft pill.
class PillLabel extends StatelessWidget {
  const new(this.text, {this.horizontalPadding = 12, super.key});

  final String text;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) => Box(
    color: context.colors.soft,
    radius: BorderRadius.circular(12),
    padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 4),
    child: Text(
      text,
      style: AppTypography.caps.copyWith(color: context.colors.accent),
    ),
  );
}

/// A progress bar. [value] runs from 0 to 1.
class Meter extends StatelessWidget {
  const new({required this.value, required this.label, super.key});

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: '${(value * 100).round()}%',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Box(
        color: context.colors.soft,
        height: 8,
        child: AnimatedFractionallySizedBox(
          duration: context.motion(const Duration(milliseconds: 500)),
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value.clamp(0, 1),
          child: Box(color: AppPalette.meter, radius: BorderRadius.circular(4)),
        ),
      ),
    ),
  );
}

/// One figure with its icon, title and caption.
class StatCard extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.tone,
    this.compact = false,
    super.key,
  });

  final String title;
  final String value;
  final String caption;
  final AppIcons icon;
  final AppTone tone;

  /// For three cards side by side on a phone: stacked, without the caption.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final sm = context.isAtLeast(Breakpoint.sm);
    final xl = context.isAtLeast(Breakpoint.xl);
    final stacked = compact && !sm;
    final colors = context.colors;
    final small = AppTypography.body.copyWith(color: colors.muted);
    final gap = xl
        ? 16.0
        : sm
        ? 12.0
        : 8.0;
    final tile = compact
        ? IconTile(icon, tone: tone)
        : IconTile.large(icon, tone: tone);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          title,
          style: small.copyWith(fontWeight: FontWeight.w500, height: 1.25),
        ),
        if (compact) const SizedBox(height: 4),
        AppText(
          value,
          style: AppTypography.display(
            stacked ? 21 : 25,
            height: 1.25,
            tracking: -.04,
          ).copyWith(color: colors.ink),
        ),
        if (!stacked) ...[
          const SizedBox(height: 2),
          Text(caption, style: small),
        ],
      ],
    );
    return Panel(
      padding: EdgeInsets.symmetric(
        vertical: 12,
        horizontal: xl
            ? 20
            : stacked
            ? 10
            : 16,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [tile, text],
            )
          : Row(
              spacing: gap,
              children: [
                tile,
                Flexible(child: text),
              ],
            ),
    );
  }
}
