import 'package:design_system/src/components/pressable.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_elevation.dart';
import 'package:design_system/src/tokens/app_motion.dart';
import 'package:design_system/src/tokens/app_radii.dart';
import 'package:design_system/src/tokens/app_spacing.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/widgets.dart';

/// One tab in [AppBottomNavigation].
@immutable
final class AppNavigationItem {
  const new({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The tab bar. A pill slides behind the icon of the selected tab.
class AppBottomNavigation extends StatelessWidget {
  const new({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  static const _pill = Size(56, 32);

  final List<AppNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.divider)),
        boxShadow: AppElevation.e2.shadows(context),
      ),
      child: SafeArea(
        top: false,
        // Larger labels would not fit side by side. The icons and the screen
        // titles repeat what they say.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth / items.length;
                return Stack(
                  children: [
                    AnimatedPositionedDirectional(
                      duration: context.motion.medium,
                      curve: AppMotion.standard,
                      start: width * selectedIndex + (width - _pill.width) / 2,
                      top: AppSpacing.xs,
                      width: _pill.width,
                      height: _pill.height,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: AppRadii.pill,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (final (index, item) in items.indexed)
                          Expanded(
                            child: _Tab(
                              item: item,
                              selected: index == selectedIndex,
                              onPressed: () => onSelected(index),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({
    required this.item,
    required this.selected,
    required this.onPressed,
  });

  final AppNavigationItem item;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: item.label,
      pressedScale: 0.95,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            SizedBox(
              height: AppBottomNavigation._pill.height,
              child: AnimatedSwitcher(
                duration: context.motion.crossfade,
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  key: ValueKey(selected),
                  size: 24,
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.textSecondary,
                ),
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: context.motion.crossfade,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? colors.textPrimary : colors.textSecondary,
              ),
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
