import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habits/habits.dart';
import 'package:streaksup_app/app/localization.dart';
import 'package:tracking/tracking.dart';

/// Opens the editor for a new habit. As wide as the page on a phone.
class NewHabitButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.isAtLeast(Breakpoint.sm) ? null : double.infinity,
    child: PrimaryButton(
      label: context.l10n.newHabit,
      icon: AppIcons.plus,
      onTap: () => showHabitEditor(
        context,
        today: context.read<TrackingCubit>().state.today,
      ),
    ),
  );
}
