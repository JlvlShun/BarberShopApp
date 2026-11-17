import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_x.dart';

/// Mensaje centrado para estados vacíos ("Sin citas") o de error.
/// Reemplaza los `Center(Text(..., style: TextStyle(color: ...)))` de las screens.
class CenteredMessage extends StatelessWidget {
  const CenteredMessage(this.message, {super.key, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: isError
                ? context.palette.danger.text
                : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
