import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/screens/nuevo_producto_screen.dart';

import '../../../core/theme/colors.dart';
import '../../../core/utils/time_format.dart';

class AgendaCajeroScreen extends ConsumerWidget {
  const AgendaCajeroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    return usuarioAsync.when(
      loading: () => CircularProgressIndicator(),
      error: ((error, stack) => Text('$error')),
      data: (usuario) {
        return Scaffold(
          appBar: CustomAppBar(titulo: 'Ordenes'),

          bottomNavigationBar: usuario == null
              ? null
              : CustomBottomNav(usuario: usuario),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NuevoProductoScreen(),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
          body: const AgendaCajeroBodyWidget(),
        );
      },
    );
  }
}

class AgendaCajeroBodyWidget extends ConsumerWidget {
  const AgendaCajeroBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordenProxAsync = ref.watch(ordenProximaProvider);
    final ordenesAsync = ref.watch(ordenesPendientesProvider);
    return Column(
      children: [
        Padding(
          padding: AppStyles.paddingPantalla,
          child: ordenProxAsync.when(
            data: (ordenProxima) {
              if (ordenProxima == null) {
                return const Center(child: Text('No hay proxima orden'));
              }
              return OrdenCard(orden: ordenProxima);
            },
            error: (error, stack) => Center(child: Text('Error: $error')),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
        Expanded(
          child: ordenesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (ordenes) {
              if (ordenes.isEmpty) {
                return const Center(child: Text('No hay ordenes pendientes'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: ordenes.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final orden = ordenes[index];

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.acento),
                    ),
                    child: ListTile(
                      title: Text(
                        orden.nombreCliente ?? 'Venta Directa',
                        style: AppStyles.textoTarjeta,
                      ),
                      subtitle: Text(
                        '\$${orden.montoTotal}',
                        style: AppStyles.detalle,
                      ),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatearFechaCorta(orden.fecha),
                            style: AppStyles.detalle,
                          ),
                          Text(
                            formatearHora(orden.fecha),
                            style: AppStyles.detalle,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
