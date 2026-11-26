import 'package:barbershop_app/features/ordenes/screens/cobrar_orden_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdenCard extends ConsumerWidget {
  final Orden orden;

  const OrdenCard({super.key, required this.orden});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = orden.totalServicios + orden.totalProductos;

    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                orden.nombreCliente ?? 'Venta directa',
                style: AppStyles.tituloSeccion,
              ),
              subtitle: Text(
                'Total: ${formatearMonto(total)}',
                style: AppStyles.monto,
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatearFechaCorta(orden.fecha),
                    style: AppStyles.detalle,
                  ),
                  Text(formatearHora(orden.fecha), style: AppStyles.detalle),
                ],
              ),
            ),

            SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CobrarOrdenScreen(orden: orden),
                    ),
                  );
                },
                child: const Text('Ver orden'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
