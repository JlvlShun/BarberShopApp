import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:material_ui/material_ui.dart';

/// Calendario simple: 1 fila de 7 días en Semanal, o CalendarDatePicker nativo en Mensual.
class CalendarioAgenda extends StatelessWidget {
  const CalendarioAgenda({
    super.key,
    required this.esMensual,
    required this.fechaActual,
    required this.diaElegido,
    required this.onCambiarSemana,
    required this.onElegirDia,
  });

  final bool esMensual;
  final DateTime fechaActual;
  final DateTime? diaElegido;
  final ValueChanged<int> onCambiarSemana;
  final ValueChanged<DateTime> onElegirDia;

  bool _esMismoDia(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    // Vista MENSUAL: calendario nativo de Flutter (sin cálculos manuales)
    if (esMensual) {
      return Card(
        child: CalendarDatePicker(
          initialDate: diaElegido ?? fechaActual,
          firstDate: DateTime(2024),
          lastDate: DateTime(2030),
          onDateChanged: onElegirDia,
        ),
      );
    }

    // Vista SEMANAL: Lunes a Domingo de la semana actual
    final lunes = DateTime(
      fechaActual.year,
      fechaActual.month,
      fechaActual.day,
    ).subtract(Duration(days: fechaActual.weekday - 1));
    final domingo = lunes.add(const Duration(days: 6));
    const letrasDias = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => onCambiarSemana(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(
                  '${lunes.day}/${lunes.month} - ${domingo.day}/${domingo.month}/${domingo.year}',
                  style: AppStyles.textoTarjeta,
                ),
                IconButton(
                  onPressed: () => onCambiarSemana(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  _botonDia(lunes.add(Duration(days: i)), letrasDias[i]),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonDia(DateTime dia, String letra) {
    final seleccionado = diaElegido != null && _esMismoDia(dia, diaElegido!);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: InkWell(
          onTap: () => onElegirDia(dia),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: seleccionado
                  ? AppColors.acento
                  : AppColors.superficieApagada,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  letra,
                  style: TextStyle(
                    fontSize: 11,
                    color: seleccionado
                        ? AppColors.textoBotonPrincipal
                        : AppColors.textoApagado,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${dia.day}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: seleccionado
                        ? AppColors.textoBotonPrincipal
                        : AppColors.textoPrincipal,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
