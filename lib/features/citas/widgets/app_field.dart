import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_x.dart';

/// Campo de texto con la etiqueta encima y ayuda opcional debajo,
/// como en el mockup. El aspecto del campo sale de `inputDecorationTheme`.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm - 2,
      children: [
        Text(label, style: context.text.bodySmall),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          decoration: InputDecoration(hintText: hint, errorText: errorText),
        ),
        if (helper != null)
          Text(
            helper!,
            style: context.text.bodySmall?.copyWith(color: context.palette.faint),
          ),
      ],
    );
  }
}
