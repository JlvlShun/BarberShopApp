import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/caja/widgets/caja_resumen_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';

class CajaBarberoView extends StatelessWidget {
  final Usuario usuario;
  final List<Transaccion> transacciones;
  final List<Orden> ordenes;

  const CajaBarberoView({
    super.key,
    required this.usuario,
    required this.transacciones,
    required this.ordenes,
  });

  @override
  Widget build(BuildContext context) {
    final ordenesPorId = {for (final orden in ordenes) orden.id: orden};

    int totalGenerado = 0;
    int cantidadCortes = 0;

    for (final t in transacciones) {
      if (t.tipoTransaccion != TipoTransaccion.ingreso) continue;

      final orden = ordenesPorId[t.idOrden];

      if (orden == null || orden.barberoId != usuario.id) continue;

      totalGenerado += orden.totalServicios;
      cantidadCortes += orden.servicios.length;
    }

    final comision = totalGenerado * usuario.porcentajeComision / 100;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: CajaResumenCard(
            titulo: 'Mis ganancias',
            monto: formatearMonto(comision.toStringAsFixed(0)),
            descripcion: 'Comision del periodo seleccionado',
          ),
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: CajaResumenCard(
                titulo: 'Total generado',
                monto: formatearMonto(totalGenerado.toString()),
                descripcion: 'Antes de comision',
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: CajaResumenCard(
                titulo: 'Cortes',
                monto: cantidadCortes.toString(),
                descripcion: 'Realizados',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
