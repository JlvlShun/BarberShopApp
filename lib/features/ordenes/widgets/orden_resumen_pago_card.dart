import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';

class OrdenResumenPagoCard extends StatelessWidget {
  final int total;
  final MetodoPago metodoPago;
  final bool procesando;
  final bool puedeCobrar;
  final ValueChanged<MetodoPago> onCambiarMetodo;
  final VoidCallback onCobrar;
  final VoidCallback onAnular;

  const OrdenResumenPagoCard({
    super.key,
    required this.total,
    required this.metodoPago,
    required this.procesando,
    required this.puedeCobrar,
    required this.onCambiarMetodo,
    required this.onCobrar,
    required this.onAnular,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen del pago', style: AppStyles.tituloSeccion),

            const SizedBox(height: 8),

            DropdownButtonFormField<MetodoPago>(
              initialValue: metodoPago,
              decoration: const InputDecoration(labelText: 'Metodo de pago'),
              items: const [
                DropdownMenuItem(
                  value: MetodoPago.efectivo,
                  child: Text('Efectivo'),
                ),
                DropdownMenuItem(
                  value: MetodoPago.debito,
                  child: Text('Debito'),
                ),
                DropdownMenuItem(
                  value: MetodoPago.transferencia,
                  child: Text('Transferencia'),
                ),
              ],
              onChanged: procesando
                  ? null
                  : (valor) {
                      if (valor != null) {
                        onCambiarMetodo(valor);
                      }
                    },
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total a pagar'),
                Text(formatearMonto(total.toString()), style: AppStyles.monto),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: puedeCobrar && !procesando ? onCobrar : null,
                    child: const Text('Cobrar'),
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: OutlinedButton(
                    onPressed: procesando ? null : onAnular,
                    child: const Text('Anular'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
