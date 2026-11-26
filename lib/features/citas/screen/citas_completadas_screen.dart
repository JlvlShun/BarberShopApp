import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/screens/cobrar_orden_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Muestra las órdenes completadas que todavía esperan el cobro.
class CitasCompletadasScreen extends ConsumerWidget {
  const CitasCompletadasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordenesAsync = ref.watch(ordenesPendientesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Citas completadas')),
      body: ordenesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (ordenes) {
          if (ordenes.isEmpty) {
            return const Center(
              child: Text(
                'No hay citas pendientes por cobrar.',
                style: AppStyles.subtitulo,
              ),
            );
          }

          return ListView.separated(
            padding: AppStyles.paddingPantalla,
            itemCount: ordenes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final orden = ordenes[i];
              final hora =
                  '${orden.fecha.hour.toString().padLeft(2, '0')}:${orden.fecha.minute.toString().padLeft(2, '0')}';
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CobrarOrdenScreen(orden: orden),
                      ),
                    );
                  },
                  leading: Text(hora, style: AppStyles.monto),
                  title: Text(
                    orden.nombreCliente ?? 'Cliente',
                    style: AppStyles.textoTarjeta,
                  ),
                  subtitle: Text(
                    '${orden.servicios.length} servicio(s) · ${orden.productos.length} producto(s)',
                    style: AppStyles.detalle,
                  ),
                  trailing: Text(
                    '\$${orden.montoTotal}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textoAviso,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
