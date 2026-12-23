import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:profile/profile.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:streaksup_app/app/router/app_router.dart';
import 'package:streaksup_app/app/router/routes.dart';
import 'package:tracking/tracking.dart';

/// The header and the scrolling content of a page.
class WorkspacePage extends StatefulWidget {
  const new({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  bool _showReminders = false;

  void _toggleReminders() => setState(() => _showReminders = !_showReminders);

  @override
  Widget build(BuildContext context) {
    final sm = context.isAtLeast(Breakpoint.sm);
    final inset = context.isAtLeast(Breakpoint.xl)
        ? 32.0
        : sm
        ? 24.0
        : 16.0;
    final viewport = MediaQuery.sizeOf(context);
    final page = SingleChildScrollView(
      // The layer keeps the pixel snapping stable while scrolling.
      child: RepaintBoundary(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.height),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    title: widget.title,
                    inset: inset,
                    remindersOpen: _showReminders,
                    onToggleReminders: _toggleReminders,
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1500),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          inset,
                          context.isAtLeast(Breakpoint.lg) ? 28 : 24,
                          inset,
                          32,
                        ),
                        child: widget.child,
                      ),
                    ),
                  ),
                  // Clears the bottom bar.
                  if (!context.isAtLeast(Breakpoint.md))
                    const SizedBox(height: 80),
                ],
              ),
              if (_showReminders)
                Positioned(
                  top: 60 + MediaQuery.paddingOf(context).top,
                  right: 12,
                  width: viewport.width < 364 ? viewport.width - 24 : 340,
                  child: _RemindersPopover(onClose: _toggleReminders),
                ),
            ],
          ),
        ),
      ),
    );
    return CallbackShortcuts(
      bindings: {
        if (_showReminders)
          const SingleActivator(LogicalKeyboardKey.escape): _toggleReminders,
      },
      child: page,
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.title,
    required this.inset,
    required this.remindersOpen,
    required this.onToggleReminders,
  });

  final String title;
  final double inset;
  final bool remindersOpen;
  final VoidCallback onToggleReminders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final muted = TextStyle(color: colors.muted);
    final log = context.watch<TrackingCubit>().state;
    final profile = context.watch<ProfileCubit>().state;
    return Box(
      color: colors.panel,
      border: BorderSide(color: colors.line),
      sides: const {AxisDirection.down},
      minHeight: 68 + MediaQuery.paddingOf(context).top,
      padding: EdgeInsets.fromLTRB(
        inset,
        MediaQuery.paddingOf(context).top,
        inset,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: context.isAtLeast(Breakpoint.md)
                ? Row(
                    spacing: 8,
                    children: [
                      Text(l10n.workspace, style: muted),
                      AppIcon(AppIcons.right, size: 12, color: colors.muted),
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: AppTypography.semibold,
                        ),
                      ),
                    ],
                  )
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Tappable(
                      onTap: () => context.go(Routes.overview),
                      label: l10n.home,
                      builder: (context, _) =>
                          const SizedBox(height: 44, child: Brand()),
                    ),
                  ),
          ),
          Row(
            spacing: context.isAtLeast(Breakpoint.sm) ? 12 : 6,
            children: [
              if (context.isAtLeast(Breakpoint.lg))
                Row(
                  spacing: 8,
                  children: [
                    AppIcon(AppIcons.calendar, size: 16, color: colors.muted),
                    Text(context.longDate(log.today), style: muted),
                  ],
                ),
              _RemindersButton(
                open: remindersOpen,
                hasReminders:
                    profile.remindersEnabled &&
                    log.upcomingReminders.isNotEmpty,
                onTap: onToggleReminders,
              ),
              Tappable(
                onTap: () => context.go(Routes.settings),
                label: l10n.openProfile,
                builder: (context, states) => Box(
                  color: states.hovered ? colors.soft : null,
                  radius: BorderRadius.circular(12),
                  width: 44,
                  height: 44,
                  child: Center(child: Avatar(name: profile.name)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RemindersButton extends StatelessWidget {
  const new({
    required this.open,
    required this.hasReminders,
    required this.onTap,
  });

  final bool open;
  final bool hasReminders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      expanded: open,
      child: Tappable(
        onTap: onTap,
        label: context.l10n.upcomingReminders,
        builder: (context, states) => Box(
          color: states.hovered ? colors.soft : null,
          border: BorderSide(color: colors.line),
          radius: BorderRadius.circular(12),
          width: 44,
          height: 44,
          child: Stack(
            children: [
              Center(
                child: AppIcon(AppIcons.bell, size: 19, color: colors.muted),
              ),
              if (hasReminders)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Box(
                    color: AppPalette.notification,
                    border: BorderSide(color: colors.panel),
                    radius: BorderRadius.circular(4),
                    width: 8,
                    height: 8,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemindersPopover extends StatelessWidget {
  const new({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Takes the focus, so that Escape reaches the page.
    return Focus(
      autofocus: true,
      skipTraversal: true,
      child: Panel(
        shadows: AppShadows.extraLarge,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    l10n.reminders,
                    style: AppTypography.heading,
                    isHeader: true,
                  ),
                  GhostButton.icon(
                    icon: AppIcons.close,
                    size: 17,
                    semanticLabel: l10n.closeReminders,
                    onTap: onClose,
                  ),
                ],
              ),
            ),
            ReminderList(
              enabled: context.watch<ProfileCubit>().state.remindersEnabled,
              onOpen: context.openHabit,
            ),
          ],
        ),
      ),
    );
  }
}
