import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hintText,
    this.labelAbove = false,
    this.labelStyle,
    this.compact = false,
    this.controller,
    this.validator,
    this.keyboardType,
    this.obscureText = false,
  });

  final String label;
  final String? hintText;
  final bool labelAbove;
  final TextStyle? labelStyle;
  final bool compact;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool obscureText;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(11));

    final field = TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: TextStyle(
        color: colors.onSurface,
        fontSize: compact ? 13 : null,
        height: compact ? 19 / 13 : null,
      ),
      decoration: InputDecoration(
        labelText: labelAbove ? null : label,
        hintText: hintText,
        filled: true,
        fillColor: compact ? const Color(0xFFF9FAFB) : colors.surface,
        border: border,
        enabledBorder: compact
            ? border.copyWith(
                borderSide: const BorderSide(color: Color(0xFFE6EAF0)),
              )
            : null,
        isDense: compact ? true : null,
        constraints: compact ? const BoxConstraints(minHeight: 39) : null,
        contentPadding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
            : null,
      ),
    );

    if (!labelAbove) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: labelStyle ?? Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 6),
        Semantics(textField: true, label: label, child: field),
      ],
    );
  }
}
