import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_x.dart';

enum AppCardTone {
  /// Tarjeta normal (fila de lista, bloque de información).
  normal,

  /// Tarjeta destacada (próxima cita, efectivo esperado).
  highlight,

  /// Tarjeta atenuada (cita cancelada).
  muted,
}

/// Tarjeta estándar de la app. El color, borde y radio salen del tema.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.tone = AppCardTone.normal,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final AppCardTone tone;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final destacada = tone == AppCardTone.highlight;
    final palette = context.palette;

    return Card(
      color: destacada ? palette.hero : null,
      shape: destacada
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              side: BorderSide(color: palette.heroBorder),
            )
          : null,
      child: Opacity(
        opacity: tone == AppCardTone.muted ? 0.55 : 1,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
