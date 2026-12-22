import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// A ring that fills, for the first page.
class RingIllustration extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final vivid = context.colors.primaryVivid;
    return ProgressRing(
      value: 1,
      size: 200,
      stroke: 18,
      color: vivid,
      center: Icon(AppIcons.flameFill, size: 88, color: vivid),
    );
  }
}

/// A Monday, Wednesday and Friday habit checking itself off, for the second
/// page. The days between stay empty and the streak still grows.
class StreakIllustration extends StatefulWidget {
  const new({super.key});

  @override
  State<StreakIllustration> createState() => _StreakIllustrationState();
}

class _StreakIllustrationState extends State<StreakIllustration> {
  static const List<int> _scheduled = [
    DateTime.monday,
    DateTime.wednesday,
    DateTime.friday,
  ];
  static const _step = Duration(milliseconds: 450);

  Timer? _timer;
  int _done = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (context.motion.isReduced) {
      _done = _scheduled.length;
    } else if (_done < _scheduled.length) {
      _timer = Timer.periodic(_step, (timer) {
        setState(() => _done++);
        if (_done == _scheduled.length) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final letters = MaterialLocalizations.of(context).narrowWeekdays;
    return AppCard.raised(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                Expanded(
                  child: Column(
                    children: [
                      MediaQuery.withNoTextScaling(
                        child: Text(
                          letters[day % 7],
                          style: AppTypography.labelMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: _scheduled.contains(day)
                            ? FittedBox(
                                child: CompletionCheck(
                                  value: _scheduled.indexOf(day) < _done,
                                  onChanged: null,
                                  semanticLabel: '',
                                ),
                              )
                            : Center(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: colors.progressTrack,
                                    borderRadius: AppRadii.pill,
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          MediaQuery.withNoTextScaling(
            child: StreakChip(streak: _done, semanticLabel: ''),
          ),
        ],
      ),
    );
  }
}

/// A calendar that fills up over the weeks, for the third page.
class HeatmapIllustration extends StatelessWidget {
  const new({super.key});

  static const _weeks = [
    [0, 1, 0, 0, 1, 0, 0],
    [1, 0, 1, 0, 1, 0, 0],
    [1, 2, 0, 1, 2, 0, 1],
    [2, 1, 2, 0, 2, 1, 0],
    [2, 2, 1, 3, 2, 0, 1],
    [3, 2, 3, 2, 3, 1, 2],
    [3, 4, 2, 3, 4, 2, 1],
    [4, 3, 4, 3, 4, 2, 3],
    [4, 4, 3, 4, 4, 3, 4],
    [4, 4, 4, 4, 3, 4, 4],
  ];

  @override
  Widget build(BuildContext context) {
    return const AppCard.raised(
      child: SizedBox(
        width: 240,
        child: CalendarHeatmap(weeks: _weeks, semanticLabel: ''),
      ),
    );
  }
}
