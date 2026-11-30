import 'package:barbershop_app/core/providers/fecha_notifier.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_card.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_proxima_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/screens/nuevo_producto_screen.dart';

import '../../../core/widgets/caja_fecha_navegacion.dart';
import 'cobrar_orden_screen.dart';

class AgendaCajeroScreen extends ConsumerWidget {
  const AgendaCajeroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    return usuarioAsync.when(
      loading: () => CircularProgressIndicator(),
      error: ((error, stack) => Text('$error')),
      data: (usuario) {
        if (usuario == null) {
          return Scaffold(body: Center(child: Text('Usuario inválido')));
        }
        return Scaffold(
          appBar: CustomAppBar(
            titulo: 'Ordenes',
            subtitulo:
                '${usuario.nombre} - ${usuario.roles.map((r) => r.name).join(', ')}',
          ),

          bottomNavigationBar: CustomBottomNav(usuario: usuario),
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

class AgendaCajeroBodyWidget extends ConsumerStatefulWidget {
  const AgendaCajeroBodyWidget({super.key});

  @override
  ConsumerState<AgendaCajeroBodyWidget> createState() =>
      _AgendaCajeroBodyWidgetState();
}

class _AgendaCajeroBodyWidgetState
    extends ConsumerState<AgendaCajeroBodyWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final fechaSeleccionada = ref.watch(diaProvider);
    final ordenProxAsync = ref.watch(ordenProximaProvider);
    final ordenesAsync = ref.watch(ordenesPorDiaProvider(fechaSeleccionada));

    return Padding(
      padding: AppStyles.paddingPantalla,
      child: Column(
        children: [
          SelectorNavegacion(
            textoPeriodo: obtenerTextoPeriodo('Dia', fechaSeleccionada),
            onAnterior: () => ref.read(diaProvider.notifier).moverDia(-1),
            onSiguiente: () => ref.read(diaProvider.notifier).moverDia(1),
          ),
          SizedBox(height: 12),
          if (ordenProxAsync.value != null) ...[
            OrdenProximaCard(orden: ordenProxAsync.value!),
          ],
          SizedBox(height: 8),
          Expanded(
            child: ordenesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (ordenes) {
                if (ordenes.isEmpty) {
                  return const Center(child: Text('No hay ordenes pendientes'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(top: 20, bottom: 20),
                  itemCount: ordenes.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final orden = ordenes[index];

                    return OrdenCard(
                      orden: orden,
                      onLongPress: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CobrarOrdenScreen(orden: orden),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
