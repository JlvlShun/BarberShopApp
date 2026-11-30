import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/caja/providers/caja_filtro_providers.dart';
import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/core/widgets/caja_fecha_navegacion.dart';
import 'package:barbershop_app/features/caja/widgets/caja_admin_view.dart';
import 'package:barbershop_app/features/caja/widgets/caja_barbero_view.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';

import '../../usuarios/models/usuario.dart';

class CajaScreen extends ConsumerWidget {
  const CajaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    return usuarioAsync.when(
      loading: () => Scaffold(
        body: Column(
          children: [
            Text('Cargando datos...'),
            Center(child: const CircularProgressIndicator()),
          ],
        ),
      ),
      error: (error, stack) => Scaffold(body: Center(child: Text('$error'))),
      data: (usuario) {
        if (usuario == null) {
          return const Scaffold(
            body: Center(child: Text('No se encontró el usuario')),
          );
        }
        return Scaffold(
          appBar: CustomAppBar(
            titulo: 'Caja',
            subtitulo:
                '${usuario.nombre} - ${usuario.roles.map((r) => r.name).join(', ')}',
            acciones: [
              TextButton(
                onPressed: () {
                  ref
                      .read(cajaFiltroProvider.notifier)
                      .cambiarTipoPeriodo('Dia');
                },
                child: const Text('Dia'),
              ),

              TextButton(
                onPressed: () {
                  ref
                      .read(cajaFiltroProvider.notifier)
                      .cambiarTipoPeriodo('Mes');
                },
                child: const Text('Mes'),
              ),
            ],
          ),
          bottomNavigationBar: CustomBottomNav(usuario: usuario),
          body: CajaBodyWidget(usuarioActual: usuario),
        );
      },
    );
  }
}

class CajaBodyWidget extends ConsumerWidget {
  final Usuario usuarioActual;
  const CajaBodyWidget({super.key, required this.usuarioActual});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(cajaFiltroProvider);
    final esMes = filtro.periodo == 'Mes';
    final fechas = obtenerInicioFin(filtro.periodo, filtro.fechaSeleccionada);

    final cajaAsync = esMes
        ? ref.watch(cajaProvider(Caja.idPara(filtro.fechaSeleccionada)))
        : null;

    final transaccionesAsync = esMes
        ? ref.watch(
            transaccionPorMesProvider((
              anio: filtro.fechaSeleccionada.year,
              mes: filtro.fechaSeleccionada.month,
            )),
          )
        : ref.watch(
            transaccionesPorFechaProvider((fechas['inicio']!, fechas['fin']!)),
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SelectorNavegacion(
            textoPeriodo: obtenerTextoPeriodo(
              filtro.periodo,
              filtro.fechaSeleccionada,
            ),
            onAnterior: () {
              ref.read(cajaFiltroProvider.notifier).moverFecha(-1);
            },
            onSiguiente: () {
              ref.read(cajaFiltroProvider.notifier).moverFecha(1);
            },
          ),
          const SizedBox(height: 20),
          transaccionesAsync.when(
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Text('Error: $error'),
            data: (transacciones) {
              final ordenes = <Orden>[];

              for (final t in transacciones) {
                if (t.idOrden == null) continue;

                final orden = ref.watch(ordenProvider(t.idOrden!)).value;

                if (orden != null) {
                  ordenes.add(orden);
                }
              }

              if (esMes && usuarioActual.puedeCobrar && cajaAsync!.isLoading) {
                return const CircularProgressIndicator();
              }

              if (esMes && usuarioActual.puedeCobrar && cajaAsync!.hasError) {
                return Text('Error caja: ${cajaAsync.error}');
              }

              if (usuarioActual.puedeCobrar) {
                return CajaAdminView(
                  caja: esMes ? cajaAsync?.value : null,
                  transacciones: transacciones,
                  ordenes: ordenes,
                );
              }

              return CajaBarberoView(
                usuario: usuarioActual,
                transacciones: transacciones,
                ordenes: ordenes,
              );
            },
          ),
        ],
      ),
    );
  }
}
