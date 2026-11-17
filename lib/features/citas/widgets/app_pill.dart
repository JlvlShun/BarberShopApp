import 'package:flutter/material.dart';

import 'package:barbershop_app/core/theme/theme_x.dart';
import 'package:barbershop_app/core/theme/app_spacing.dart';
import 'package:barbershop_app/core/theme/app_palette.dart';

/// Etiqueta de estado con punto de color ("● Pendiente", "● Cancelada").
/// Con `filled: false` se dibuja solo el punto y el texto, sin fondo
/// ("● Realizado").
class AppPill extends StatelessWidget {
  const AppPill(
    this.label, {
    super.key,
    this.tone = AppTone.neutral,
    this.dot = true,
    this.filled = true,
  });

  final String label;
  final AppTone tone;
  final bool dot;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.palette.tone(tone);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled ? c.pillBg : null,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: filled
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 5)
            : EdgeInsets.zero,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (dot)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
              ),
            Text(label, style: context.text.labelMedium?.copyWith(color: c.text)),
          ],
        ),
      ),
    );
  }
}
