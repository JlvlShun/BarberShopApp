import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:material_ui/material_ui.dart';

class CitaCard extends StatelessWidget {
  final Cita cita;
  final VoidCallback? onLongPress;
  const CitaCard({super.key, required this.cita, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final hora =
        '${cita.fecha.hour.toString().padLeft(2, '0')}:${cita.fecha.minute.toString().padLeft(2, '0')}';

    String textoEstado = 'Pendiente';
    Color colorTexto = AppColors.textoPendiente;
    Color colorFondo = AppColors.fondoPendiente;

    if (cita.estado == EstadoCita.completada) {
      textoEstado = 'Completada';
      colorTexto = AppColors.textoCompletada;
      colorFondo = AppColors.fondoCompletada;
    }
    if (cita.estado == EstadoCita.cancelada) {
      textoEstado = 'Cancelada';
      colorTexto = AppColors.textoCancelada;
      colorFondo = AppColors.fondoCancelada;
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onLongPress: onLongPress,
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(hora, style: AppStyles.monto),
            Text(
              '${cita.fecha.day}/${cita.fecha.month}',
              style: AppStyles.detalle,
            ),
          ],
        ),
        title: Text(cita.nombreCliente, style: AppStyles.textoTarjeta),
        subtitle: Text(cita.nombreBarbero, style: AppStyles.detalle),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            textoEstado,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorTexto,
            ),
          ),
        ),
      ),
    );
  }
}
