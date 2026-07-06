import 'package:flutter/material.dart';

/// Reusable styled text field for authentication screens.
///
/// Styling is driven by [InputDecorationTheme] defined in [AppTheme] —
/// no inline decoration overrides are applied here.
///
/// Supports password visibility toggle, autofill, `enabled` state for
/// loading scenarios, and per-interaction validation.
class AuthTextField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final IconData prefixIcon;

  /// When `true`, renders a password toggle suffix icon and obscures text.
  final bool isPassword;

  /// Set to `false` to disable the field during async loading operations.
  final bool enabled;

  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  /// Hints for the platform autofill service (e.g. [AutofillHints.email]).
  final List<String>? autofillHints;

  /// Defaults to [AutovalidateMode.onUserInteraction] so errors surface
  /// as the user types, rather than only on submit.
  final AutovalidateMode autovalidateMode;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.hintText,
    this.isPassword = false,
    this.enabled = true,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.autofillHints,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: widget.validator,
      enabled: widget.enabled,
      autofillHints: widget.autofillHints,
      autovalidateMode: widget.autovalidateMode,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        prefixIcon: Icon(widget.prefixIcon),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                ),
                onPressed: widget.enabled
                    ? () => setState(() => _obscureText = !_obscureText)
                    : null,
              )
            : null,
      ),
    );
  }
}
