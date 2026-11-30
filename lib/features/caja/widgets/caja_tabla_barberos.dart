import 'package:barbershop_app/features/caja/models/resumen_barbero.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';

import '../../../core/utils/string_formatter.dart';

class CajaTablaBarberos extends StatelessWidget {
  final List<ResumenBarbero> barberos;

  const CajaTablaBarberos({super.key, required this.barberos});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Por barbero', style: AppStyles.tituloSeccion),
            const SizedBox(height: 16),

            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.4),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
              },
              children: [
                const TableRow(
                  children: [
                    Text('Barbero', style: AppStyles.etiqueta),
                    Text('Cortes', style: AppStyles.etiqueta),
                    Text('Comision', style: AppStyles.etiqueta),
                  ],
                ),

                ...barberos.map((barbero) {
                  return TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(barbero.nombre),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          formatearMonto(
                            barbero.totalCortes.toStringAsFixed(0),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          formatearMonto(barbero.comision.toStringAsFixed(0)),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
            if (barberos.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: Text('No hay barberos registrados'),
              ),
          ],
        ),
      ),
    );
  }
}
