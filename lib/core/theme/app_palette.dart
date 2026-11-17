import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tonos semánticos reutilizables por pills, notas y banners.
enum AppTone { neutral, success, warning, danger }

/// Colores de un tono.
@immutable
class ToneColors {
  const ToneColors({
    required this.accent, // punto / ícono
    required this.text, // texto de pill
    required this.noteText, // texto de nota/banner
    required this.noteBg, // fondo de nota/banner
    required this.pillBg, // fondo de pill
    required this.border, // borde de nota/banner
  });

  final Color accent;
  final Color text;
  final Color noteText;
  final Color noteBg;
  final Color pillBg;
  final Color border;

  static ToneColors lerp(ToneColors a, ToneColors b, double t) => ToneColors(
        accent: Color.lerp(a.accent, b.accent, t)!,
        text: Color.lerp(a.text, b.text, t)!,
        noteText: Color.lerp(a.noteText, b.noteText, t)!,
        noteBg: Color.lerp(a.noteBg, b.noteBg, t)!,
        pillBg: Color.lerp(a.pillBg, b.pillBg, t)!,
        border: Color.lerp(a.border, b.border, t)!,
      );
}

/// Colores de la app que Material no cubre en su `ColorScheme`.
/// Se leen con `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.neutral,
    required this.success,
    required this.warning,
    required this.danger,
    required this.efectivo,
    required this.transferencia,
    required this.debito,
    required this.hero,
    required this.heroBorder,
    required this.faint,
  });

  final ToneColors neutral;
  final ToneColors success;
  final ToneColors warning;
  final ToneColors danger;

  final Color efectivo;
  final Color transferencia;
  final Color debito;

  final Color hero; // fondo de tarjeta destacada
  final Color heroBorder;
  final Color faint; // texto aún más tenue que onSurfaceVariant

  ToneColors tone(AppTone tone) {
    switch (tone) {
      case AppTone.neutral:
        return neutral;
      case AppTone.success:
        return success;
      case AppTone.warning:
        return warning;
      case AppTone.danger:
        return danger;
    }
  }

  static const dark = AppPalette(
    neutral: ToneColors(
      accent: AppColors.textMuted,
      text: AppColors.textSoft,
      noteText: AppColors.textNote,
      noteBg: AppColors.surface,
      pillBg: AppColors.border,
      border: AppColors.border,
    ),
    success: ToneColors(
      accent: AppColors.success,
      text: AppColors.successText,
      noteText: AppColors.successNote,
      noteBg: AppColors.successBg,
      pillBg: AppColors.successBg,
      border: Color(0x66199E70), // efectivo @ 40 %
    ),
    warning: ToneColors(
      accent: AppColors.warning,
      text: AppColors.warningText,
      noteText: AppColors.warningText,
      noteBg: AppColors.warningBg,
      pillBg: AppColors.warningBg,
      border: Color(0x59FAB219), // warning @ 35 %
    ),
    danger: ToneColors(
      accent: AppColors.danger,
      text: AppColors.dangerText,
      noteText: AppColors.dangerText,
      noteBg: AppColors.dangerBg,
      pillBg: AppColors.dangerPill,
      border: Color(0x66D03B3B), // danger @ 40 %
    ),
    efectivo: AppColors.efectivo,
    transferencia: AppColors.transferencia,
    debito: AppColors.debito,
    hero: AppColors.hero,
    heroBorder: AppColors.heroBorder,
    faint: AppColors.textFaint,
  );

  @override
  AppPalette copyWith({
    ToneColors? neutral,
    ToneColors? success,
    ToneColors? warning,
    ToneColors? danger,
    Color? efectivo,
    Color? transferencia,
    Color? debito,
    Color? hero,
    Color? heroBorder,
    Color? faint,
  }) =>
      AppPalette(
        neutral: neutral ?? this.neutral,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        danger: danger ?? this.danger,
        efectivo: efectivo ?? this.efectivo,
        transferencia: transferencia ?? this.transferencia,
        debito: debito ?? this.debito,
        hero: hero ?? this.hero,
        heroBorder: heroBorder ?? this.heroBorder,
        faint: faint ?? this.faint,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      neutral: ToneColors.lerp(neutral, other.neutral, t),
      success: ToneColors.lerp(success, other.success, t),
      warning: ToneColors.lerp(warning, other.warning, t),
      danger: ToneColors.lerp(danger, other.danger, t),
      efectivo: Color.lerp(efectivo, other.efectivo, t)!,
      transferencia: Color.lerp(transferencia, other.transferencia, t)!,
      debito: Color.lerp(debito, other.debito, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
    );
  }
}
