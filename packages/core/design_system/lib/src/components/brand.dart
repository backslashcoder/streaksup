import 'package:design_system/src/foundation/app_text.dart';
import 'package:design_system/src/foundation/box.dart';
import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_colors.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';

/// The flame on its purple tile.
class BrandMark extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Box(
    color: AppPalette.brand,
    radius: BorderRadius.all(Radius.circular(11)),
    width: 36,
    height: 36,
    child: Center(
      child: AppIcon(AppIcons.flame, size: 22, color: AppPalette.flame),
    ),
  );
}

/// The mark and the name. A brand name is not translated.
class Brand extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      const BrandMark(),
      AppText.rich(
        TextSpan(
          text: 'Streaks',
          children: [
            TextSpan(
              text: 'Up',
              style: TextStyle(color: context.colors.accent),
            ),
          ],
        ),
        style: AppTypography.display(
          22,
          tracking: -.065,
        ).copyWith(color: context.colors.ink),
      ),
    ],
  );
}

/// The initials of [name] in a circle.
class Avatar extends StatelessWidget {
  const new({required this.name, super.key});

  final String name;

  static final _spaces = RegExp(r'\s+');

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(_spaces).where((word) => word.isNotEmpty);
    final initials = words
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    return ExcludeSemantics(
      child: Box(
        color: AppPalette.avatar,
        border: const BorderSide(color: AppPalette.avatarBorder),
        radius: BorderRadius.circular(18),
        width: 36,
        height: 36,
        child: Center(
          child: Text(
            initials.isEmpty ? 'A' : initials,
            style: AppTypography.bold.copyWith(
              fontSize: 13,
              height: 1.5,
              color: AppPalette.onAvatar,
            ),
          ),
        ),
      ),
    );
  }
}
