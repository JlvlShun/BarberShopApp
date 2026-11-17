import 'package:flutter/widgets.dart';

/// Espaciados (múltiplos de 4).
class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Padding horizontal estándar de una pantalla.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: lg);
}

/// Radios de borde.
class AppRadius {
  AppRadius._();
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Alturas de componentes.
class AppSizes {
  AppSizes._();
  static const double button = 52;
  static const double buttonCompact = 40;
  static const double fab = 64;
  static const double navBar = 72;
}
