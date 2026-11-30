import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/caja/widgets/caja_resumen_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/caja/widgets/caja_metodos_pago.dart';
import 'package:barbershop_app/features/caja/widgets/caja_tabla_barberos.dart';
import 'package:barbershop_app/features/caja/models/resumen_barbero.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';

class CajaAdminView extends ConsumerWidget {
  final Caja? caja;
  final List<Transaccion> transacciones;
  final List<Orden> ordenes;

  const CajaAdminView({
    super.key,
    this.caja,
    required this.transacciones,
    required this.ordenes
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barberosAsync = ref.watch(barberosProvider);

    int ingresos = 0;
    int cortes = 0;
    int ventas = 0;
    int gastos = 0;
    int efectivo = 0;
    int transferencia = 0;
    int debito = 0;
    int cantidadCortes = 0;
    int cantidadProductos = 0;

    final ordenesPorId = {for (final orden in ordenes) orden.id: orden};

    final cortesPorBarbero = <String, int>{};

    for (final t in transacciones) {
      if (t.tipoTransaccion == TipoTransaccion.egreso) {
        gastos += t.monto.abs();
      }

      if (t.tipoTransaccion == TipoTransaccion.ingreso) {
        ingresos += t.monto;

        final orden = ordenesPorId[t.idOrden];

        if (orden != null) {
          cortes += orden.totalServicios;
          ventas += orden.totalProductos;
          cantidadCortes += orden.servicios.length;

          for (final producto in orden.productos) {
            cantidadProductos += producto.cantidad;
          }

          if (orden.barberoId != null) {
            cortesPorBarbero.update(
              orden.barberoId!,
              (actual) => actual + orden.totalServicios,
              ifAbsent: () => orden.totalServicios,
            );
          }
        }
      }

      if (t.tipoTransaccion == TipoTransaccion.ingreso) {
        if (t.metodoPago == MetodoPago.efectivo) {
          efectivo += t.monto;
        } else if (t.metodoPago == MetodoPago.transferencia) {
          transferencia += t.monto;
        } else {
          debito += t.monto;
        }
      }
    }

    if (caja != null) {
      ingresos = caja!.totalIngresos;
      gastos = caja!.totalEgresos;
    }

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: CajaResumenCard(
            titulo: 'Total de ingresos',
            monto: formatearMonto(ingresos.toString()),
            descripcion: 'Ingresos del periodo seleccionado'
          )
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: CajaResumenCard(
                titulo: 'Cortes',
                monto: formatearMonto(cortes.toString()),
                descripcion: '$cantidadCortes realizados'
              )
            ),
            const SizedBox(width: 12),

            Expanded(
              child: CajaResumenCard(
                titulo: 'Ventas',
                monto: formatearMonto(ventas.toString()),
                descripcion: '$cantidadProductos productos'
              )
            ),
            const SizedBox(width: 12),

            Expanded(
              child: CajaResumenCard(
                titulo: 'Gastos',
                monto: formatearMonto(gastos.toString()),
                descripcion: 'Egresos del periodo'
              )
            ),
          ],
        ),
        const SizedBox(height: 20),

        CajaMetodosPago(
          efectivo: efectivo,
          transferencia: transferencia,
          debito: debito,
        ),
        const SizedBox(height: 20),

        barberosAsync.when(
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error al cargar barberos: $error'),

          data: (barberos) {
            final resumenes = barberos.map((barbero) {
              return ResumenBarbero(
                nombre: barbero.nombre,
                totalCortes: cortesPorBarbero[barbero.id] ?? 0,
                porcentajeComision: barbero.porcentajeComision.toDouble(),
              );
            }).toList();

            return CajaTablaBarberos(barberos: resumenes);
          },
        ),
      ],
    );
  }
}
