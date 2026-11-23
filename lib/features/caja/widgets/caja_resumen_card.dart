import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';

class CajaResumenCard extends StatelessWidget {
  final String titulo;
  final String monto;
  final String descripcion;

  const CajaResumenCard({
    super.key,
    required this.titulo,
    required this.monto,
    required this.descripcion,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: AppStyles.subtitulo),
            const SizedBox(height: 8),

            Text(monto, style: AppStyles.montoGrande),
            const SizedBox(height: 6),

            Text(descripcion, style: AppStyles.detalle),
          ],
        ),
      ),
    );
  }
}
