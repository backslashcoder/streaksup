import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:profile/src/domain/entities/theme_preference.dart';
import 'package:profile/src/l10n/profile_localizations.dart';
import 'package:profile/src/presentation/cubit/profile_cubit.dart';
import 'package:profile/src/presentation/cubit/theme_cubit.dart';

/// The profile, the preferences and the account.
class SettingsPage extends StatelessWidget {
  const new({
    required this.onOpenChallenges,
    required this.onOpenAchievements,
    required this.onSignIn,
    super.key,
  });

  final VoidCallback onOpenChallenges;
  final VoidCallback onOpenAchievements;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context);
    final wide = context.isAtLeast(Breakpoint.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.title, description: l10n.subtitle),
        ResponsiveGrid(
          columns: context.isAtLeast(Breakpoint.lg) ? const [1, 1] : const [1],
          gap: 20,
          stretch: false,
          children: [
            Section(
              title: l10n.profileTitle,
              description: l10n.profileCaption,
              child: const _ProfileForm(),
            ),
            Section(
              title: l10n.preferences,
              description: l10n.preferencesCaption,
              child: const _Preferences(),
            ),
            Section(
              title: l10n.explore,
              description: l10n.exploreCaption,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 20 : 16,
                  vertical: 16,
                ),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    GhostButton(
                      label: l10n.challenges,
                      leading: AppIcons.target,
                      leadingSize: 18,
                      trailing: AppIcons.right,
                      trailingSize: 14,
                      onTap: onOpenChallenges,
                    ),
                    GhostButton(
                      label: l10n.achievements,
                      leading: AppIcons.trophy,
                      leadingSize: 18,
                      trailing: AppIcons.right,
                      trailingSize: 14,
                      onTap: onOpenAchievements,
                    ),
                  ],
                ),
              ),
            ),
            Section(
              title: l10n.account,
              description: l10n.accountCaption,
              child: _Account(onSignIn: onSignIn),
            ),
          ],
        ),
      ],
    );
  }
}

EdgeInsets _sectionPadding(BuildContext context) => EdgeInsets.symmetric(
  horizontal: context.isAtLeast(Breakpoint.sm) ? 24 : 20,
  vertical: 20,
);

class _ProfileForm extends StatefulWidget {
  const new();

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final _name = TextEditingController(
    text: context.read<ProfileCubit>().state.name,
  );
  late final _email = TextEditingController(
    text: context.read<ProfileCubit>().state.email,
  );

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = ProfileLocalizations.of(context);
    final saved = context.read<ProfileCubit>().update(
      name: _name.text,
      email: _email.text,
    );
    showToast(context, saved ? l10n.profileSaved : l10n.profileInvalid);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context);
    final name = context.watch<ProfileCubit>().state.name;
    final save = PrimaryButton(label: l10n.saveProfile, onTap: _save);
    return Padding(
      padding: _sectionPadding(context),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              spacing: 12,
              children: [
                Avatar(name: name),
                Flexible(child: Text(name, style: AppTypography.bold)),
              ],
            ),
            Field(
              label: l10n.name,
              child: AppTextField(
                controller: _name,
                maxLength: 60,
                autofillHints: const [AutofillHints.name],
                onSubmitted: (_) => _save(),
              ),
            ),
            Field(
              label: l10n.email,
              child: AppTextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _save(),
              ),
            ),
            if (context.isAtLeast(Breakpoint.sm))
              Align(alignment: AlignmentDirectional.centerStart, child: save)
            else
              save,
          ],
        ),
      ),
    );
  }
}

class _Preferences extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context);
    final colors = context.colors;
    final profile = context.watch<ProfileCubit>();
    final enabled = profile.state.remindersEnabled;
    return Padding(
      padding: _sectionPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Field(
            label: l10n.appearance,
            child: AppSelect(
              values: ThemePreference.values,
              value: context.watch<ThemeCubit>().state,
              labelOf: (theme) => switch (theme) {
                .light => l10n.themeLight,
                .dark => l10n.themeDark,
              },
              onChanged: context.read<ThemeCubit>().select,
            ),
          ),
          Tappable(
            onTap: () => profile.enableReminders(enabled: !enabled),
            toggled: enabled,
            builder: (context, _) => Box(
              border: BorderSide(color: colors.line),
              radius: BorderRadius.circular(12),
              minHeight: 44,
              padding: const EdgeInsets.all(12),
              child: Row(
                spacing: 16,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.inAppReminders,
                          style: AppTypography.semibold,
                        ),
                        Text(
                          l10n.inAppRemindersCaption,
                          style: TextStyle(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                  AppCheckbox(value: enabled),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Account extends StatelessWidget {
  const new({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = ProfileLocalizations.of(context);
    return Padding(
      padding: _sectionPadding(context).copyWith(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Disclosure(
            title: l10n.privacy,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                l10n.privacyBody,
                style: AppTypography.bodyRelaxed.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              GhostButton(label: l10n.previewSignIn, onTap: onSignIn),
              GhostButton(
                label: l10n.logOut,
                color: AppPalette.danger,
                onTap: onSignIn,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
