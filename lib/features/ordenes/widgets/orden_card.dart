import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdenCard extends ConsumerWidget {
  final Orden orden;
  final VoidCallback? onLongPress;
  const OrdenCard({super.key, required this.orden, this.onLongPress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = orden.totalServicios + orden.totalProductos;

    String textoEstado = 'Pendiente';
    Color colorTexto = AppColors.textoPendiente;
    Color colorFondo = AppColors.fondoPendiente;

    if (orden.estado == EstadoOrden.pagada) {
      textoEstado = 'Pagada';
      colorTexto = AppColors.textoCompletada;
      colorFondo = AppColors.fondoCompletada;
    }
    if (orden.estado == EstadoOrden.anulada) {
      textoEstado = 'Anulada';
      colorTexto = AppColors.textoCancelada;
      colorFondo = AppColors.fondoCancelada;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        onLongPress: onLongPress,
        leading: Container(
          padding: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            border: Border(
              right: BorderSide(color: AppColors.acento, width: 1),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                formatearHora(orden.fecha),
                style: AppStyles.monto.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(formatearFechaCorta(orden.fecha), style: AppStyles.detalle),
            ],
          ),
        ),
        title: Text(
          '${orden.nombreCliente}',
          style: AppStyles.textoTarjeta.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Icon(
                Icons.content_cut_rounded,
                size: 14,
                color: AppStyles.detalle.color,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: orden.barberoId == null
                    ? Text('Sin barbero asignado', style: AppStyles.detalle)
                    : ref
                          .watch(nombreUsuarioProvider(orden.barberoId!))
                          .when(
                            loading: () =>
                                Text('Cargando...', style: AppStyles.detalle),
                            error: (_, _) => Text(
                              'Barbero no encontrado',
                              style: AppStyles.detalle,
                            ),
                            data: (nombre) => Text(
                              nombre ?? 'Sin nombre',
                              style: AppStyles.detalle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$$total',
              style: AppStyles.monto.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colorFondo,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                textoEstado,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorTexto,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
