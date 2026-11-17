import 'package:flutter/material.dart';

/// Paleta cruda sacada del mockup (tema oscuro).
///
/// Regla: las screens NO usan esta clase. Solo la leen `app_theme.dart` y
/// `app_palette.dart`; las screens acceden por `context.colors` / `context.palette`.
class AppColors {
  AppColors._();

  // Superficies (de más profunda a más clara)
  static const ink = Color(0xFF060709); // botones outline, fondo más profundo
  static const background = Color(0xFF0D0E10); // fondo de pantalla
  static const surface = Color(0xFF14171A); // tarjetas
  static const surfaceHigh = Color(0xFF1B1E22); // teclas, chips, filas
  static const field = Color(0xFF252A30); // inputs
  static const hero = Color(0xFF33404A); // tarjeta destacada
  static const heroBorder = Color(0xFF394651); // borde fuerte / menú FAB

  // Bordes
  static const border = Color(0xFF2B2E34);

  // Texto
  static const text = Color(0xFFE7E8E6);
  static const textSoft = Color(0xFFCDD2D6);
  static const textNote = Color(0xFFB0B8BF);
  static const textMuted = Color(0xFF939FA8);
  static const textFaint = Color(0xFF85919A);

  // Acento (azul acero: logo, pestaña activa)
  static const accent = Color(0xFFA9BBCF);

  // Estados
  static const success = Color(0xFF0CA30C);
  static const successText = Color(0xFF6FDB6F);
  static const successNote = Color(0xFFA9D8C3);
  static const successBg = Color(0xFF0E1C19);

  static const danger = Color(0xFFD03B3B);
  static const dangerText = Color(0xFFF0A3A3);
  static const dangerBg = Color(0xFF281416);
  static const dangerPill = Color(0xFF492D2E);

  static const warning = Color(0xFFFAB219);
  static const warningText = Color(0xFFE8CE95);
  static const warningBg = Color(0xFF251E10);

  // Medios de pago
  static const efectivo = Color(0xFF199E70);
  static const transferencia = Color(0xFFD95926);
  static const debito = Color(0xFF3987E5);
}
