import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:streaksup_app/app/localization.dart';

/// Today's progress on a purple sky.
class HeroCard extends StatelessWidget {
  const new({required this.done, required this.total, super.key});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final wide = context.isAtLeast(Breakpoint.sm);
    return Stack(
      children: [
        Positioned.fill(
          child: PixelSnap(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: const CustomPaint(painter: _SkyPainter()),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: wide ? 231 : 198),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 28 : 16,
              vertical: wide ? 24 : 20,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: _HeroText(done: done, total: total, wide: wide),
                ),
                SizedBox(
                  width: wide ? 210 : 110,
                  child: Center(
                    child: _ProgressRing(
                      share: total == 0 ? 0 : done / total,
                      wide: wide,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroText extends StatelessWidget {
  const new({required this.done, required this.total, required this.wide});

  final int done;
  final int total;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lead = l10n.heroCountLead(done, total);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Box(
          color: const Color(0x1AFFFFFF),
          border: const BorderSide(color: Color(0x40FFFFFF)),
          radius: BorderRadius.circular(15),
          padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: wide ? 8 : 6,
            children: [
              const AppIcon(
                AppIcons.spark,
                size: 13,
                color: AppPalette.heroText,
              ),
              Flexible(
                child: AppText(
                  l10n.todaysProgress,
                  style: AppTypography.caps.copyWith(
                    letterSpacing: 12 * (wide ? .12 : .06),
                    color: AppPalette.heroText,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: wide ? 16 : 12),
        AppText(
          '$lead${wide ? '\n' : ' '}${l10n.heroCountTail}',
          style: AppTypography.display(
            wide ? 36 : 25,
            height: 1.13,
            tracking: -.045,
          ).copyWith(color: AppPalette.onBrand),
          isHeader: true,
        ),
        SizedBox(height: wide ? 12 : 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 265),
          child: Text(
            total == 0
                ? l10n.heroNone
                : done == total
                ? l10n.heroAll
                : l10n.heroSome,
            style: (wide ? AppTypography.bodyRelaxed : AppTypography.body)
                .copyWith(color: AppPalette.heroText),
          ),
        ),
      ],
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const new({required this.share, required this.wide});

  final double share;
  final bool wide;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: share),
    duration: context.motion(const Duration(milliseconds: 700)),
    curve: const Cubic(.4, 0, .2, 1),
    builder: (context, value, child) => Stack(
      children: [
        PixelSnap(
          child: CustomPaint(
            size: Size.square(wide ? 173 : 110),
            painter: _RingPainter(value),
          ),
        ),
        ?child,
      ],
    ),
    child: SizedBox.square(
      dimension: wide ? 173 : 110,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppText(
            context.l10n.percent((share * 100).round()),
            style: AppTypography.display(
              wide ? 45 : 28,
              height: 1,
              tracking: -.065,
            ).copyWith(color: AppPalette.onBrand),
          ),
          SizedBox(height: wide ? 8 : 4),
          Text(
            context.l10n.heroComplete,
            style: AppTypography.medium.copyWith(color: AppPalette.heroCaption),
          ),
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const new(this.share);

  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 174);
    const center = Offset(87, 87);
    final paint = Paint()
      ..color = AppPalette.ringTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, 74, paint);
    if (share <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 74),
      -math.pi / 2,
      2 * math.pi * share,
      false,
      paint..color = AppPalette.ring,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.share != share;
}

/// The gradient, the orbits and the stars.
class _SkyPainter extends CustomPainter {
  const new();

  static final Path _stars = parseSvgPath(
    'M260 79q2 8 10 10-8 2-10 10-2-8-10-10 8-2 10-10Z '
    'M544 44q1 6 7 7-6 1-7 7-1-6-7-7 6-1 7-7Z '
    'M515 238q2 7 9 9-7 2-9 9-2-7-9-9 7-2 9-9Z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..shader = _gradient(size));

    // The drawing is 580 x 290 and covers the right 87% of the card.
    final width = size.width * .87;
    final scale = math.max(width / 580, size.height / 290);
    canvas
      ..clipRect(Rect.fromLTRB(size.width - width, 0, size.width, size.height))
      ..translate(size.width - 580 * scale, (size.height - 290 * scale) / 2)
      ..scale(scale);

    final star = Paint()..color = AppPalette.heroStar;
    canvas
      ..save()
      ..translate(435, 145)
      ..rotate(-29 * math.pi / 180);
    for (var i = 0; i < 7; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 2 * (124.0 + i * 23),
          height: 2 * (51.0 + i * 14),
        ),
        Paint()
          ..color = AppPalette.heroOrbit
          ..style = PaintingStyle.stroke,
      );
    }
    canvas
      ..restore()
      ..drawPath(_stars, star)
      ..drawCircle(const Offset(289, 220), 3, star)
      ..drawCircle(const Offset(564, 173), 2, star);
  }

  /// A CSS gradient at 112 degrees: 0 points up and the angle runs clockwise.
  /// Its ends reach the corners.
  static Shader _gradient(Size size) {
    const angle = 112 * math.pi / 180;
    final direction = Offset(math.sin(angle), -math.cos(angle));
    final length =
        size.width * direction.dx.abs() + size.height * direction.dy.abs();
    final center = size.center(Offset.zero);
    return LinearGradient(
      colors: const [
        AppPalette.heroStart,
        AppPalette.heroMiddle,
        AppPalette.heroEnd,
      ],
      stops: const [.02, .59, 1],
      begin: _alignment(center - direction * (length / 2), size),
      end: _alignment(center + direction * (length / 2), size),
    ).createShader(Offset.zero & size);
  }

  static Alignment _alignment(Offset point, Size size) =>
      Alignment(point.dx / size.width * 2 - 1, point.dy / size.height * 2 - 1);

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}
