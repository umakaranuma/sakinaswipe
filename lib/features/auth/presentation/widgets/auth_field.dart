import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sakina_swipe/core/theme/app_spacing.dart';

/// A text box of the account forms. With [isSecret] it hides what is typed,
/// and lets the user peek at it.
class AuthField extends StatefulWidget {
  const AuthField({
    required this.controller,
    required this.label,
    this.isSecret = false,
    this.keyboard,
    this.autofillHints,
    this.maxLength,
    this.digitsOnly = false,
    this.errorText,
    this.autofocus = false,
    this.action = TextInputAction.next,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool isSecret;
  final TextInputType? keyboard;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final bool digitsOnly;
  final String? errorText;
  final bool autofocus;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      autofocus: widget.autofocus,
      obscureText: widget.isSecret && _isHidden,
      keyboardType: widget.keyboard,
      textInputAction: widget.action,
      autofillHints: widget.autofillHints,
      maxLength: widget.maxLength,
      autocorrect: false,
      enableSuggestions: !widget.isSecret,
      inputFormatters: [
        if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
      ],
      onSubmitted: widget.onSubmitted == null
          ? null
          : (_) => widget.onSubmitted!(),
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: widget.errorText,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: const OutlineInputBorder(borderRadius: AppRadius.md),
        suffixIcon: widget.isSecret
            ? IconButton(
                tooltip: _isHidden ? 'Show password' : 'Hide password',
                icon: Icon(
                  _isHidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _isHidden = !_isHidden),
              )
            : null,
      ),
    );
  }
}
