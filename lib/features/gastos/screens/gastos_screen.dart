import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/caja/widgets/caja_resumen_card.dart';
import 'package:barbershop_app/core/widgets/caja_fecha_navegacion.dart';
import 'package:barbershop_app/core/providers/fecha_notifier.dart';
import 'package:barbershop_app/features/gastos/widgets/gastos_item_widget.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/gastos/screens/nuevo_gasto_screen.dart';

class GastosScreen extends ConsumerWidget {
  const GastosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);

    return usuarioAsync.when(
      data: (usuario) {
        if (!usuario!.esAdmin) {
          return Scaffold(
            body: Center(child: Text('Acceso solo para administradores')),
          );
        }

        return Scaffold(
          appBar: CustomAppBar(
            titulo: 'Gastos del local',
            subtitulo: usuario.nombre,
          ),

          bottomNavigationBar: CustomBottomNav(usuario: usuario),

          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NuevoGastoScreen(),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
          body: const GastosBodyWidget(),
        );
      },
      error: (error, stack) => Center(child: Text('Error: $error')),
      loading: () => Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}

class GastosBodyWidget extends ConsumerWidget {
  const GastosBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fechaSeleccionada = ref.watch(mesProvider);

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
          SelectorNavegacion(
            textoPeriodo: obtenerTextoPeriodo('Mes', fechaSeleccionada),
            onAnterior: () {
              ref.read(mesProvider.notifier).moverMes(-1);
            },
            onSiguiente: () {
              ref.read(mesProvider.notifier).moverMes(1);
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
                      monto: formatearMonto(totalGastado.toString()),
                      descripcion: '${gastos.length} gastos registrados',
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (gastos.isEmpty)
                    const Text('No hay gastos registrados en este mes'),

                  ...gastos.map(
                    (gastos) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GastosItemWidget(transaccion: gastos),
                    ),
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
