import 'package:barbershop_app/features/ordenes/screens/cobrar_orden_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';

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
            Text(
              orden.nombreCliente ?? 'Venta directa',
              style: AppStyles.tituloSeccion,
            ),
            const SizedBox(height: 8),

            Text('Total: ${formatearMonto(total)}', style: AppStyles.monto),

            SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CobrarOrdenScreen(orden: orden),
                        ),
                      );
                    },
                    child: const Text('Cobrar'),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final confirmar = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Anular orden'),
                          content: const Text(
                            'Seguro que quieres anular esta orden?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancelar'),
                            ),

                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Confirmar'),
                            ),
                          ],
                        ),
                      );

                      if (confirmar != true || !context.mounted) return;

                      try {
                        await ref
                            .read(ordenRepositoryProvider)
                            .anularOrden(orden.id);

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Orden anulada correctamente'),
                          ),
                        );
                      } catch (error) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error al anular: $error')),
                        );
                      }
                    },
                    child: const Text('Anular'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
