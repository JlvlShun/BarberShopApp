import 'package:barbershop_app/features/citas/screen/cita_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cita.dart';

class CitaProximaCard extends ConsumerWidget {
  final Cita cita;

  const CitaProximaCard({super.key, required this.cita});

  String _textoTiempoRestante(DateTime fecha) {
    final diferencia = fecha.difference(DateTime.now());
    if (diferencia.isNegative) return 'Ahora';
    if (diferencia.inMinutes < 60) {
      return 'en ${diferencia.inMinutes} min';
    }
    if (diferencia.inHours < 24) {
      final horas = diferencia.inHours;
      final mins = diferencia.inMinutes % 60;
      return mins > 0 ? 'en ${horas}h ${mins}m' : 'en ${horas}h';
    }
    return formatearFechaCorta(fecha);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TU PRÓXIMA CITA',
                  style: textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                    color: textTheme.bodySmall?.color,
                  ),
                ),
                Text(
                  _textoTiempoRestante(cita.fecha),
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  formatearHora(cita.fecha),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cita.nombreCliente,
                        style: AppStyles.tituloSeccion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cita.nombreBarbero,
                        style: textTheme.bodyMedium?.copyWith(
                          color: textTheme.bodySmall?.color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade200,
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CitaFormScreen(cita: cita),
                    ),
                  );
                },
                icon: const Icon(Icons.check, size: 20),
                label: const Text(
                  'Cerrar y cobrar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
