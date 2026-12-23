import 'package:challenges/src/domain/entities/challenge.dart';
import 'package:challenges/src/l10n/challenges_localizations.dart';
import 'package:challenges/src/presentation/cubit/challenges_cubit.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracking/tracking.dart';

/// The challenges the user can join, is in, or has finished.
class ChallengesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ChallengesLocalizations.of(context);
    final log = context.watch<TrackingCubit>().state;
    final (:tab, :joined) = context.watch<ChallengesCubit>().state;
    final cards = [
      for (final challenge in Challenge.values)
        if (challenge.progress(log, joined: joined[challenge])
            case final progress when _tabOf(progress.status) == tab)
          _ChallengeCard(challenge: challenge, progress: progress),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.title, description: l10n.subtitle),
        const _Tabs(),
        const SizedBox(height: 20),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Panel(
              child: EmptyText(switch (tab) {
                .active => l10n.emptyActive,
                .discover => l10n.emptyDiscover,
                .completed => l10n.emptyCompleted,
              }),
            ),
          )
        else
          ResponsiveGrid(
            columns: context.isAtLeast(Breakpoint.xl)
                ? const [1, 1, 1]
                : context.isAtLeast(Breakpoint.sm)
                ? const [1, 1]
                : const [1],
            gap: 16,
            children: cards,
          ),
      ],
    );
  }

  static ChallengeTab _tabOf(ChallengeStatus status) => switch (status) {
    .open || .expired => ChallengeTab.discover,
    .active => ChallengeTab.active,
    .completed => ChallengeTab.completed,
  };
}

class _Tabs extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = ChallengesLocalizations.of(context);
    final colors = context.colors;
    final cubit = context.watch<ChallengesCubit>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tab in ChallengeTab.values)
          _TabFrame(
            selected: tab == cubit.state.tab,
            child: GhostButton(
              label: switch (tab) {
                .active => l10n.tabActive,
                .discover => l10n.tabDiscover,
                .completed => l10n.tabCompleted,
              },
              selected: tab == cubit.state.tab,
              background: tab == cubit.state.tab ? colors.soft : colors.panel,
              border: tab == cubit.state.tab ? null : colors.line,
              onTap: () => cubit.showTab(tab),
            ),
          ),
      ],
    );
  }
}

/// Rings the selected tab without making it larger.
class _TabFrame extends StatelessWidget {
  const new({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) => Box(
    radius: BorderRadius.circular(12),
    shadows: selected
        ? [BoxShadow(color: context.colors.accent, spreadRadius: 1)]
        : null,
    child: child,
  );
}

class _ChallengeCard extends StatelessWidget {
  const new({required this.challenge, required this.progress});

  final Challenge challenge;
  final ChallengeProgress progress;

  void _join(BuildContext context) {
    context.read<ChallengesCubit>().join(challenge);
    showToast(context, ChallengesLocalizations.of(context).joined);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ChallengesLocalizations.of(context);
    final colors = context.colors;
    final (name, description, icon, tone) = switch (challenge) {
      .showUp => (
        l10n.showUpName,
        l10n.showUpDescription,
        AppIcons.flame,
        AppTone.coral,
      ),
      .mindfulMornings => (
        l10n.mindfulName,
        l10n.mindfulDescription,
        AppIcons.sun,
        AppTone.violet,
      ),
      .everydayEnergy => (
        l10n.energyName,
        l10n.energyDescription,
        AppIcons.walk,
        AppTone.mint,
      ),
      .turnThePage => (
        l10n.pageName,
        l10n.pageDescription,
        AppIcons.book,
        AppTone.blue,
      ),
    };
    final status = progress.status;
    return Panel(
      padding: EdgeInsets.all(context.isAtLeast(Breakpoint.sm) ? 24 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconTile.large(icon, tone: tone),
              PillLabel(l10n.duration(challenge.days)),
            ],
          ),
          const SizedBox(height: 16),
          AppText(name, style: AppTypography.heading),
          const SizedBox(height: 8),
          Text(
            description,
            style: AppTypography.bodyRelaxed.copyWith(color: colors.muted),
          ),
          // Lines up the buttons of a row of cards.
          if (context.isAtLeast(Breakpoint.sm)) const Spacer(),
          const SizedBox(height: 16),
          if (status == .open || status == .expired)
            PrimaryButton(
              label: status == .expired ? l10n.tryAgain : l10n.join,
              onTap: () => _join(context),
            )
          else ...[
            Meter(
              value: progress.daysDone / challenge.days,
              label: l10n.progressLabel,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.progress(progress.daysDone, challenge.days),
              style: AppTypography.semibold.copyWith(color: colors.accent),
            ),
          ],
        ],
      ),
    );
  }
}
