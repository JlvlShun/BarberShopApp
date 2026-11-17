import 'package:flutter/material.dart';

/// Tipografías. Cambiar una fuente = cambiar SOLO este archivo
/// (y declararla en pubspec.yaml si es una fuente propia).
class AppFonts {
  AppFonts._();

  /// null = fuente del sistema (Roboto en Android, SF en iOS).
  /// El mockup usa una sans neutra; si quieres fijar una (p. ej. Inter),
  /// decláralo en pubspec.yaml y pon aquí su nombre.
  static const String? body = null;

  /// Serif para la marca ("THE BOSS BARBERS"). El mockup usa una serif bold.
  static const String? brand = null;
  static const List<String> brandFallback = ['Georgia', 'Times New Roman', 'serif'];
}

/// Escala tipográfica (tamaños medidos del mockup, en px lógicos).
///
///  displayLarge   48 bold  → monto grande ($13.000 en Caja)
///  displayMedium  34 bold  → monto que se teclea
///  displaySmall   26 bold  → hora destacada (próxima cita)
///  headlineMedium 24 serif → marca
///  titleLarge     17 bold  → título de pantalla
///  titleMedium    15       → nombre en listas
///  titleSmall     14 bold  → monto en listas
///  bodyLarge      15       → texto de inputs
///  bodyMedium     14       → texto corrido
///  bodySmall      12 muted → subtítulos y ayudas
///  labelLarge     16 bold  → botones
///  labelMedium    12       → pills, chips, tabs
///  labelSmall     10.5 caps→ etiquetas de sección ("HOY · 5 CITAS")
class AppTypography {
  AppTypography._();

  static TextTheme textTheme({required Color color, required Color muted}) {
    TextStyle s(double size, FontWeight weight,
            {Color? c, double? spacing, double? height}) =>
        TextStyle(
          fontFamily: AppFonts.body,
          fontSize: size,
          fontWeight: weight,
          color: c ?? color,
          letterSpacing: spacing,
          height: height,
        );

    return TextTheme(
      displayLarge: s(48, FontWeight.w700, spacing: -1),
      displayMedium: s(34, FontWeight.w700),
      displaySmall: s(26, FontWeight.w700),
      headlineMedium: TextStyle(
        fontFamily: AppFonts.brand,
        fontFamilyFallback: AppFonts.brandFallback,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: color,
      ),
      titleLarge: s(17, FontWeight.w700),
      titleMedium: s(15, FontWeight.w500),
      titleSmall: s(14, FontWeight.w700),
      bodyLarge: s(15, FontWeight.w400),
      bodyMedium: s(14, FontWeight.w400),
      bodySmall: s(12, FontWeight.w400, c: muted),
      labelLarge: s(16, FontWeight.w700),
      labelMedium: s(12, FontWeight.w500),
      labelSmall: s(10.5, FontWeight.w700, c: muted, spacing: 1.4),
    );
  }
}
