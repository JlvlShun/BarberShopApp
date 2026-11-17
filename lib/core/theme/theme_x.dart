import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Atajos para leer el tema desde cualquier widget:
///   context.colors.primary · context.text.titleLarge · context.palette.efectivo
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
