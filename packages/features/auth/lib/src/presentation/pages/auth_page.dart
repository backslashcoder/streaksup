import 'package:auth/src/l10n/auth_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

enum AuthMode {
  signIn('sign-in'),
  signUp('sign-up'),
  forgotPassword('forgot-password'),
  resetPassword('reset-password');

  new(this.path);

  /// The mode's part of the web address.
  final String path;
}

/// The account forms. They are a preview, and say so: Phase 3 connects them
/// to Supabase.
class AuthPage extends StatefulWidget {
  const new({
    required this.mode,
    required this.onModeChanged,
    required this.onBack,
    required this.onEnter,
    super.key,
  });

  final AuthMode mode;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onBack;

  /// Called after a sign-in, or with the name after a sign-up.
  final ValueChanged<String?> onEnter;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  String? _message;

  void _show(AuthMode mode, [String? message]) {
    setState(() => _message = message);
    widget.onModeChanged(mode);
  }

  void _submit(String name) {
    final l10n = AuthLocalizations.of(context);
    switch (widget.mode) {
      case .signIn:
        widget.onEnter(null);
      case .signUp:
        widget.onEnter(name);
      case .forgotPassword:
        _show(.resetPassword, l10n.resetOpened);
      case .resetPassword:
        _show(.signIn, l10n.resetDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = _AuthForm(
      // Every mode starts with empty fields.
      key: ValueKey(widget.mode),
      mode: widget.mode,
      message: _message,
      onSubmit: _submit,
      onInvalid: (message) => setState(() => _message = message),
      onModeChanged: _show,
      onBack: widget.onBack,
    );
    return Material(
      color: context.colors.paper,
      textStyle: AppTypography.body.copyWith(color: context.colors.ink),
      child: context.isAtLeast(Breakpoint.md)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(child: _Pitch()),
                Expanded(child: form),
              ],
            )
          : form,
    );
  }
}

/// The purple half with the promise of the app.
class _Pitch extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AuthLocalizations.of(context);
    return ColoredBox(
      color: AppPalette.authPanel,
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppPalette.onBrand),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'StreaksUp',
                style: AppTypography.bold.copyWith(fontSize: 20, height: 1.4),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Box(
                    color: AppPalette.authTile,
                    radius: BorderRadius.circular(16),
                    width: 56,
                    height: 56,
                    child: const Center(
                      child: AppIcon(
                        AppIcons.flame,
                        size: 33,
                        color: AppPalette.authFlame,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppText(
                    l10n.headline,
                    style: AppTypography.display(
                      context.isAtLeast(Breakpoint.xl) ? 72 : 48,
                      height: 1.25,
                      tracking: -.05,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: Text(
                      l10n.pitch,
                      style: AppTypography.body.copyWith(
                        fontSize: 16,
                        height: 28 / 16,
                        color: AppPalette.authText,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                l10n.motto,
                style: const TextStyle(color: AppPalette.authText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthForm extends StatefulWidget {
  const new({
    required this.mode,
    required this.message,
    required this.onSubmit,
    required this.onInvalid,
    required this.onModeChanged,
    required this.onBack,
    super.key,
  });

  final AuthMode mode;
  final String? message;
  final ValueChanged<String> onSubmit;
  final ValueChanged<String> onInvalid;
  final ValueChanged<AuthMode> onModeChanged;
  final VoidCallback onBack;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+$');
  static const _minPasswordLength = 8;

  bool get _hasName => widget.mode == .signUp;
  bool get _hasEmail => widget.mode != .resetPassword;
  bool get _hasPassword => widget.mode != .forgotPassword;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AuthLocalizations.of(context);
    final name = _name.text.trim();
    if (_hasName && name.isEmpty) return widget.onInvalid(l10n.nameRequired);
    if (_hasEmail && !_emailPattern.hasMatch(_email.text.trim())) {
      return widget.onInvalid(l10n.emailInvalid);
    }
    if (_hasPassword && _password.text.length < _minPasswordLength) {
      return widget.onInvalid(l10n.passwordShort);
    }
    widget.onSubmit(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AuthLocalizations.of(context);
    final colors = context.colors;
    final mode = widget.mode;
    final title = switch (mode) {
      .signIn => l10n.signIn,
      .signUp => l10n.signUp,
      .forgotPassword => l10n.forgotPassword,
      .resetPassword => l10n.resetPassword,
    };
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(context.isAtLeast(Breakpoint.sm) ? 36 : 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 394),
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Tappable(
                    onTap: widget.onBack,
                    label: l10n.back,
                    builder: (context, _) =>
                        const SizedBox(height: 44, child: Brand()),
                  ),
                ),
                const SizedBox(height: 32),
                AppText(
                  title,
                  style: AppTypography.display(
                    30,
                    height: 1.2,
                    tracking: -.025,
                  ),
                  isHeader: true,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.previewNote,
                  style: AppTypography.bodyRelaxed.copyWith(
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: 24),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    if (_hasName)
                      Field(
                        label: l10n.fullName,
                        child: AppTextField(
                          controller: _name,
                          maxLength: 60,
                          autofillHints: const [AutofillHints.name],
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                    if (_hasEmail)
                      Field(
                        label: l10n.email,
                        child: AppTextField(
                          controller: _email,
                          placeholder: l10n.emailPlaceholder,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                    if (_hasPassword)
                      Field(
                        label: mode == .resetPassword
                            ? l10n.newPassword
                            : l10n.password,
                        child: AppTextField(
                          controller: _password,
                          placeholder: l10n.passwordPlaceholder,
                          obscure: true,
                          autofillHints: [
                            if (mode == .signIn)
                              AutofillHints.password
                            else
                              AutofillHints.newPassword,
                          ],
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                    PrimaryButton(
                      label: mode == .forgotPassword
                          ? l10n.continueToReset
                          : title,
                      onTap: _submit,
                    ),
                    if (widget.message case final message?)
                      Semantics(
                        liveRegion: true,
                        child: Box(
                          color: colors.soft,
                          radius: BorderRadius.circular(12),
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            message,
                            style: TextStyle(color: colors.accent),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  children: [
                    if (mode == .signIn) ...[
                      GhostButton(
                        label: l10n.createAccount,
                        onTap: () => widget.onModeChanged(.signUp),
                      ),
                      GhostButton(
                        label: l10n.forgotPasswordLink,
                        onTap: () => widget.onModeChanged(.forgotPassword),
                      ),
                    ] else
                      GhostButton(
                        label: l10n.backToSignIn,
                        onTap: () => widget.onModeChanged(.signIn),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
