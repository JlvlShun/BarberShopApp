import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:material_ui/material_ui.dart';

class CardMas extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final bool peligro;
  final VoidCallback? accion;

  const CardMas({
    super.key,
    required this.icono,
    required this.titulo,
    this.subtitulo,
    this.peligro = false,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: peligro ? AppColors.fondoCancelada : null,
      shape: peligro
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppStyles.radioTarjeta),
              side: const BorderSide(color: AppColors.cancelada),
            )
          : null,
      child: ListTile(
        onTap: accion,
        leading: Icon(
          icono,
          size: 20,
          color: peligro ? AppColors.textoCancelada : AppColors.textoApagado,
        ),
        title: Text(
          titulo,
          style: AppStyles.textoTarjeta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: subtitulo == null
            ? null
            : Text(subtitulo!, style: AppStyles.detalle),
      ),
    );
  }
}