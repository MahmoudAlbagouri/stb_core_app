import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/stb_colors.dart';
import '../theme/stb_tokens.dart';

/// عنوان الحقل فوقه (`.form-group label` في الويب).
class StbFieldLabel extends StatelessWidget {
  const StbFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StbSpace.s2),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.labelLarge?.copyWith(color: context.colors.textSecondary),
    ),
  );
}

class StbTextField extends StatefulWidget {
  const StbTextField({
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onFieldSubmitted,
    this.autofillHints,
    this.isPassword = false,
    this.isLtr = false,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final bool isPassword;

  /// البريد وكلمة المرور والأرقام تُكتب من اليسار.
  final bool isLtr;
  final int maxLines;

  @override
  State<StbTextField> createState() => _StbTextFieldState();
}

class _StbTextFieldState extends State<StbTextField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StbFieldLabel(widget.label),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          onFieldSubmitted: widget.onFieldSubmitted,
          autofillHints: widget.autofillHints,
          maxLines: widget.maxLines,
          obscureText: widget.isPassword && _obscured,
          textDirection: widget.isLtr ? TextDirection.ltr : null,
          textAlign: widget.isLtr ? TextAlign.end : TextAlign.start,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintTextDirection: widget.isLtr ? TextDirection.ltr : null,
            prefixIcon: widget.icon == null
                ? null
                : Icon(widget.icon, size: 18, color: colors.textMuted),
            suffixIcon: widget.isPassword
                ? IconButton(
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(
                      _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
