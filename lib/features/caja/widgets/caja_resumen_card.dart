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
            Text(
              titulo,
              style: AppStyles.subtitulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(monto, style: AppStyles.montoGrande, maxLines: 1),
            ),
            const SizedBox(height: 6),

            Text(
              descripcion,
              style: AppStyles.detalle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
