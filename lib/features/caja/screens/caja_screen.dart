import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/caja/functions/caja_fechas.dart';
import 'package:barbershop_app/features/caja/providers/caja_filtro_providers.dart';
import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/features/caja/widgets/caja_fecha_navegacion.dart';
import 'package:barbershop_app/features/caja/widgets/caja_admin_view.dart';
import 'package:barbershop_app/features/caja/widgets/caja_barbero_view.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/gastos/screens/gastos_screen.dart';

class CajaScreen extends ConsumerWidget {
  const CajaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).value;

    return Scaffold(
      appBar: CustomAppBar(
        titulo: 'Caja',
        subtitulo: usuario == null
            ? 'Cargando usuario'
            : '${usuario.nombre} - ${usuario.roles.map((r) => r.name).join(', ')}',
        acciones: [
          TextButton(
            onPressed: () {
              ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Dia');
            },
            child: const Text('Dia'),
          ),

          TextButton(
            onPressed: () {
              ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Mes');
            },
            child: const Text('Mes'),
          ),
        ],
      ),

      bottomNavigationBar: usuario == null
          ? null
          : CustomBottomNav(
              usuario: usuario,
              selectedIndex: 0,
              onDestinationSelected: (index) async {
                if (index == 1 && usuario.esAdmin) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const GastosScreen(),
                    ),
                  );
                }
                if (index == (usuario.esAdmin ? 3 : 2)) {
                  await ref.read(authRepositoryProvider).cerrarSesion();
                }
              },
            ),
      body: const CajaBodyWidget(),
    );
  }
}

class CajaBodyWidget extends ConsumerWidget {
  const CajaBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(cajaFiltroProvider);

    final usuario = ref.watch(usuarioActualProvider).value;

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
          CajaFechaNavegacion(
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

          if (usuario == null)
            const CircularProgressIndicator()
          else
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

                if (esMes && usuario.esAdmin && cajaAsync!.isLoading) {
                  return const CircularProgressIndicator();
                }

                if (esMes && usuario.esAdmin && cajaAsync!.hasError) {
                  return Text('Error caja: ${cajaAsync.error}');
                }

                if (usuario.esAdmin) {
                  return CajaAdminView(
                    caja: esMes ? cajaAsync?.value : null,
                    transacciones: transacciones,
                    ordenes: ordenes
                  );
                }

                return CajaBarberoView(
                  usuario: usuario,
                  transacciones: transacciones,
                  ordenes: ordenes
                );
              },
            ),
        ],
      ),
    );
  }
}
