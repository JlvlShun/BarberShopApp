import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Variantes de botón que el tema no cubre por defecto.
///
///   OutlinedButton(style: AppButtonStyles.danger, ...)   // "Cancelar esta cita"
///   FilledButton(style: AppButtonStyles.compact, ...)    // dentro de un Row
class AppButtonStyles {
  AppButtonStyles._();

  /// Botón destructivo (borde y texto rojos sobre fondo rojo oscuro).
  static final ButtonStyle danger = OutlinedButton.styleFrom(
    backgroundColor: AppColors.dangerBg,
    foregroundColor: AppColors.dangerText,
    side: const BorderSide(color: Color(0x66D03B3B)),
  );

  /// Botón que NO ocupa todo el ancho (para usar dentro de Row, diálogos...).
  static final ButtonStyle compact = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, AppSizes.buttonCompact)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    ),
  );
}
