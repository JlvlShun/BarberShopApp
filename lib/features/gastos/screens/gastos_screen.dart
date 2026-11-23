import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/caja/widgets/caja_resumen_card.dart';
import 'package:barbershop_app/features/caja/widgets/caja_fecha_navegacion.dart';
import 'package:barbershop_app/features/caja/functions/caja_fechas.dart';
import 'package:barbershop_app/features/gastos/providers/gastos_fecha_provider.dart';
import 'package:barbershop_app/features/gastos/widgets/gastos_item_widget.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/gastos/screens/nuevo_gasto_screen.dart';

class GastosScreen extends ConsumerWidget {
  const GastosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).value;

    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!usuario.esAdmin) {
      return const Scaffold(
        body: Center(child: Text('Acceso solo para administradores')),
      );
    }

    return Scaffold(
      appBar: const CustomAppBar(titulo: 'Gastos del local'),

      bottomNavigationBar: CustomBottomNav(
        usuario: usuario,
        selectedIndex: 1,
        onDestinationSelected: (index) async {
          if (index == 0) {
            Navigator.pop(context);
          }
          if (index == 3) {
            await ref.read(authRepositoryProvider).cerrarSesion();
          }
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NuevoGastoScreen()
            )
          );
        },
        child: const Icon(Icons.add),
      ),
      body: const GastosBodyWidget(),
    );
  }
}

class GastosBodyWidget extends ConsumerWidget {
  const GastosBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fechaSeleccionada = ref.watch(gastosFechaProvider);

    final transaccionesAsync = ref.watch(
      transaccionPorMesProvider((
        anio: fechaSeleccionada.year,
        mes: fechaSeleccionada.month,
      )),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CajaFechaNavegacion(
            textoPeriodo: obtenerTextoPeriodo('Mes', fechaSeleccionada),
            onAnterior: () {
              ref.read(gastosFechaProvider.notifier).moverMes(-1);
            },
            onSiguiente: () {
              ref.read(gastosFechaProvider.notifier).moverMes(1);
            },
          ),
          const SizedBox(height: 12),

          transaccionesAsync.when(
            loading: () => CircularProgressIndicator(),
            error: (error, stack) => Text('Error: $error'),
            data: (transacciones) {
              final gastos = transacciones
                  .where((t) => t.tipoTransaccion == TipoTransaccion.egreso)
                  .toList();

              final totalGastado = gastos.fold<int>(
                0,
                (total, gastos) => total + gastos.monto.abs(),
              );

              return Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: CajaResumenCard(
                      titulo: 'Gastos en el mes',
                      monto: formatearMonto(totalGastado),
                      descripcion: '${gastos.length} gastos registrados',
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (gastos.isEmpty)
                    const Text('No hay gastos registrados en este mes'),

                  ...gastos.map(
                    (gastos) => GastosItemWidget(transaccion: gastos),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
