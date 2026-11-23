import 'package:flutter/material.dart';

import 'colors.dart';
import 'styles.dart';

/// ETAPA 1 - Tema principal oscuro de The Boss Barbers.
class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.acento,
      onPrimary: AppColors.textoBotonPrincipal,
      secondary: AppColors.acentoClaro,
      onSecondary: AppColors.textoBotonPrincipal,
      surface: AppColors.tarjeta,
      onSurface: AppColors.textoPrincipal,
      error: AppColors.cancelada,
      onError: AppColors.textoPrincipal,
      outline: AppColors.bordeCampo,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.fondo,
      canvasColor: AppColors.fondo,
      dividerColor: AppColors.bordeSuave,

      appBarTheme: const AppBarThemeData(
        backgroundColor: AppColors.fondo,
        foregroundColor: AppColors.textoPrincipal,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),

      cardTheme: CardThemeData(
        color: AppColors.tarjeta,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.radioTarjeta),
          side: const BorderSide(color: AppColors.bordeTarjeta),
        ),
      ),

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.campoTexto,
        labelStyle: const TextStyle(color: AppColors.textoApagado),
        hintStyle: const TextStyle(color: AppColors.textoTenue),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radioCampo),
          borderSide: const BorderSide(color: AppColors.bordeCampo),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radioCampo),
          borderSide: const BorderSide(color: AppColors.bordeCampo),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radioCampo),
          borderSide: const BorderSide(
            color: AppColors.bordeActivo,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppStyles.radioCampo),
          borderSide: const BorderSide(color: AppColors.cancelada),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.botonPrincipal,
          foregroundColor: AppColors.textoBotonPrincipal,
          minimumSize: const Size(double.infinity, 48),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radioBoton),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textoPrincipal,
          minimumSize: const Size(double.infinity, 48),
          side: const BorderSide(color: AppColors.bordeCampo),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.radioBoton),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.acento,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.botonPrincipal,
        foregroundColor: AppColors.textoBotonPrincipal,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.superficieApagada,
        selectedItemColor: AppColors.acentoClaro,
        unselectedItemColor: AppColors.textoApagado,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.tarjeta,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.velo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.tarjeta,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: AppStyles.tituloSeccion,
        contentTextStyle: AppStyles.cuerpo,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.campoTexto,
        contentTextStyle: const TextStyle(color: AppColors.textoPrincipal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}