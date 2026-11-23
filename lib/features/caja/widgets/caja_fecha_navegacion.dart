import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';

class CajaFechaNavegacion extends StatelessWidget {
  final String textoPeriodo;
  final VoidCallback onAnterior;
  final VoidCallback onSiguiente;

  const CajaFechaNavegacion({
    super.key,
    required this.textoPeriodo,
    required this.onAnterior,
    required this.onSiguiente,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(onPressed: onAnterior, icon: const Icon(Icons.chevron_left)),
        Expanded(
          child: Center(
            child: Text(
              textoPeriodo,
              style: AppStyles.tituloSeccion,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          onPressed: onSiguiente,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
