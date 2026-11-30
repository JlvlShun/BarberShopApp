import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';

class GastosItemWidget extends StatelessWidget {
final Transaccion transaccion;

const GastosItemWidget({
  super.key,
  required this.transaccion
});

  @override
  Widget build(BuildContext context) {
    final fecha = formatearFechaCorta(transaccion.fecha);
    final hora = formatearHora(transaccion.fecha);
    final concepto = transaccion.concepto;
    final monto = '-${formatearMonto(transaccion.monto.abs().toString())}';
    final metodoPago = transaccion.metodoPago.name;
    const tipo = 'Gasto del local';

    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Row(
          children: [
            SizedBox(width: 65, child: Text(fecha, style: AppStyles.etiqueta)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(concepto, style: AppStyles.textoTarjeta),

                  const SizedBox(height: 6),

                  Text('$hora - $tipo', style: AppStyles.detalle),
                ],
              ),
            ),
            const SizedBox(width: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(monto, style: AppStyles.monto),

                const SizedBox(height: 6),

                Text(metodoPago, style: AppStyles.detalle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
