import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Conserva los espacios, tipos de texto y decoraciones usados en la aplicación.
class AppStyles {
  AppStyles._();

  // Separaciones y esquinas para mantener una composición uniforme.
  static const EdgeInsets paddingPantalla = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );
  static const EdgeInsets paddingTarjeta = EdgeInsets.all(16);
  static const double radioTarjeta = 16;
  static const double radioCampo = 12;
  static const double radioBoton = 12;
  static const double radioChip = 20;

  // Tipografías definidas para títulos, textos de ayuda y datos importantes.
  static const TextStyle marca = TextStyle(
    fontFamily: 'serif',
    fontSize: 25,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.8,
    color: AppColors.textoPrincipal,
  );

  static const TextStyle tituloPantalla = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.textoPrincipal,
  );

  static const TextStyle tituloSeccion = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.textoPrincipal,
  );

  static const TextStyle subtitulo = TextStyle(
    fontSize: 14,
    color: AppColors.textoApagado,
  );

  static const TextStyle textoTarjeta = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textoPrincipal,
  );

  static const TextStyle cuerpo = TextStyle(
    fontSize: 14,
    color: AppColors.textoSecundario,
  );

  static const TextStyle detalle = TextStyle(
    fontSize: 12,
    color: AppColors.textoApagado,
  );

  static const TextStyle etiqueta = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textoEtiqueta,
  );

  static const TextStyle montoGrande = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textoPrincipal,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle monto = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textoPrincipal,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  // Decoraciones reutilizadas en tarjetas, avisos y mensajes de error.
  static BoxDecoration get tarjeta => BoxDecoration(
    color: AppColors.tarjeta,
    borderRadius: BorderRadius.circular(radioTarjeta),
    border: Border.all(color: AppColors.bordeTarjeta),
  );

  static BoxDecoration get tarjetaDestacada => BoxDecoration(
    color: AppColors.tarjetaDestacada,
    borderRadius: BorderRadius.circular(radioTarjeta),
    border: Border.all(color: AppColors.bordeActivo),
  );

  static BoxDecoration get tarjetaAviso => BoxDecoration(
    color: AppColors.fondoAviso,
    borderRadius: BorderRadius.circular(radioTarjeta),
    border: Border.all(color: AppColors.aviso),
  );

  static BoxDecoration get tarjetaError => BoxDecoration(
    color: AppColors.fondoCancelada,
    borderRadius: BorderRadius.circular(radioTarjeta),
    border: Border.all(color: AppColors.cancelada),
  );

  static BoxDecoration chipEstado(Color fondo, Color borde) => BoxDecoration(
    color: fondo,
    borderRadius: BorderRadius.circular(radioChip),
    border: Border.all(color: borde),
  );
}
