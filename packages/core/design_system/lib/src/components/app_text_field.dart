import 'package:design_system/src/icons/app_icons.dart';
import 'package:design_system/src/theme/theme_context.dart';
import 'package:design_system/src/tokens/app_typography.dart';
import 'package:flutter/material.dart';

/// A text input with its label inside. Works in a [Form].
class AppTextField extends StatelessWidget {
  const new({
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.errorText,
    this.icon,
    this.enabled = true,
    this.autofocus = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.suffix,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;

  /// An error from outside the form, such as one from the server.
  final String? errorText;
  final IconData? icon;
  final bool enabled;
  final bool autofocus;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autofillHints: autofillHints,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      obscureText: obscureText,
      style: AppTypography.bodyLarge.copyWith(
        color: enabled ? colors.textPrimary : colors.textDisabled,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixIcon: icon == null ? null : Icon(icon, size: 20),
        suffixIcon: suffix,
        // The limit is enforced; a visible counter only adds noise.
        counterText: '',
      ),
    );
  }
}

/// A password input with a button that shows or hides the text.
class AppPasswordField extends StatefulWidget {
  const new({
    required this.label,
    required this.showLabel,
    required this.hideLabel,
    this.controller,
    this.errorText,
    this.enabled = true,
    this.isNew = false,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;

  /// Name of the button while the text is hidden, such as "Show password".
  final String showLabel;

  /// Name of the button while the text is visible.
  final String hideLabel;
  final TextEditingController? controller;
  final String? errorText;
  final bool enabled;

  /// Asks the password manager to suggest a new password.
  final bool isNew;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      controller: widget.controller,
      errorText: widget.errorText,
      icon: AppIcons.lock,
      enabled: widget.enabled,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: [
        if (widget.isNew) AutofillHints.newPassword else AutofillHints.password,
      ],
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: _obscure,
      suffix: IconButton(
        icon: Icon(_obscure ? AppIcons.eye : AppIcons.eyeSlash, size: 20),
        tooltip: _obscure ? widget.showLabel : widget.hideLabel,
        onPressed: widget.enabled
            ? () => setState(() => _obscure = !_obscure)
            : null,
      ),
    );
  }
}
