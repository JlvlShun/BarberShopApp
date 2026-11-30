import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/colors.dart';

class CajaMetodosPago extends StatelessWidget {
  final int efectivo;
  final int transferencia;
  final int debito;

  const CajaMetodosPago({
    super.key,
    required this.efectivo,
    required this.transferencia,
    required this.debito,
  });

  @override
  Widget build(BuildContext context) {
    final total = efectivo + transferencia + debito;

    const colorEfectivo = AppColors.efectivo;
    const colorTransferencia = AppColors.transferencia;
    const colorDebito = AppColors.debito;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ingresos por metodo de pago',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  if (total == 0)
                    const Expanded(
                      child: SizedBox(
                        height: 14,
                        child: ColoredBox(color: Colors.grey),
                      ),
                    ),

                  if (efectivo > 0)
                    Expanded(
                      flex: efectivo,
                      child: const ColoredBox(
                        color: colorEfectivo,
                        child: SizedBox(height: 14),
                      ),
                    ),

                  if (transferencia > 0)
                    Expanded(
                      flex: transferencia,
                      child: const ColoredBox(
                        color: colorTransferencia,
                        child: SizedBox(height: 14),
                      ),
                    ),

                  if (debito > 0)
                    Expanded(
                      flex: debito,
                      child: const ColoredBox(
                        color: colorDebito,
                        child: SizedBox(height: 14),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _filaMetodo('Efectivo', efectivo, colorEfectivo),

            _filaMetodo('Transferencia', transferencia, colorTransferencia),

            _filaMetodo('Debito', debito, colorDebito),
          ],
        ),
      ),
    );
  }

  Widget _filaMetodo(String nombre, int monto, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(child: Text(nombre)),

          Text(formatearMonto(monto.toString())),
        ],
      ),
    );
  }
}
