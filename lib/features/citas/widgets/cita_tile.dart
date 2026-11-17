import 'package:barbershop_app/core/theme/app_palette.dart';
import 'package:barbershop_app/core/theme/app_spacing.dart';
import 'package:barbershop_app/core/theme/theme_x.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/citas/widgets/app_card.dart';
import 'package:barbershop_app/features/citas/widgets/app_pill.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:flutter/material.dart';

/// Fila de una cita en la agenda.
///
/// - pendiente  → pill gris "Pendiente"
/// - cancelada  → fila atenuada, hora tachada y pill roja
/// - completada → "Realizado" + monto + método (si se pasan `monto`/`metodoPago`)
class CitaTile extends StatelessWidget {
  const CitaTile({
    super.key,
    required this.cita,
    this.monto,
    this.metodoPago,
    this.onTap,
    this.onLongPress,
  });

  final Cita cita;
  final int? monto;
  final MetodoPago? metodoPago;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final cancelada = cita.estado == EstadoCita.cancelada;
    final text = context.text;

    return AppCard(
      tone: cancelada ? AppCardTone.muted : AppCardTone.normal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          Text(
            cita.fecha.hhmm,
            style: text.titleSmall?.copyWith(
              decoration: cancelada ? TextDecoration.lineThrough : null,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cita.nombreCliente, style: text.titleMedium),
                Text(cita.nombreBarbero, style: text.bodySmall),
              ],
            ),
          ),
          _Estado(cita: cita, monto: monto, metodoPago: metodoPago),
        ],
      ),
    );
  }
}

class _Estado extends StatelessWidget {
  const _Estado({required this.cita, this.monto, this.metodoPago});

  final Cita cita;
  final int? monto;
  final MetodoPago? metodoPago;

  @override
  Widget build(BuildContext context) {
    switch (cita.estado) {
      case EstadoCita.pendiente:
        return const AppPill('Pendiente');
      case EstadoCita.cancelada:
        return const AppPill('Cancelada', tone: AppTone.danger);
      case EstadoCita.completada:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 2,
          children: [
            Placeholder()
          ],
        );
    }
  }
}
