//funciones para manejo de fechas

//obtener lunes
DateTime obtenerLunes(DateTime fecha) {
    int diferencia = fecha.weekday - DateTime.monday;

    return fecha.subtract(Duration(days: diferencia));
  }

//manejo de dias de la semana
  String obtenerDiaSemana(DateTime fecha) {
    const dias = [
      'Lunes',
      'Martes',
      'Miercoles',
      'Jueves',
      'Viernes',
      'Sabado',
      'Domingo',
    ];
    return dias[fecha.weekday - 1];
  }

//manejo de meses del año
  String obtenerMes(DateTime fecha) {
    const meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return meses[fecha.month - 1];
  }

//obtener texto periodo
String obtenerTextoPeriodo(String periodo, DateTime fechaSeleccionada) {
    if (periodo == 'Dia') {
      return '${obtenerDiaSemana(fechaSeleccionada)} '
          '${fechaSeleccionada.day} '
          '${obtenerMes(fechaSeleccionada)} '
          '${fechaSeleccionada.year}';
    }

    if (periodo == 'Semana') {
      DateTime lunes = obtenerLunes(fechaSeleccionada);

      DateTime domingo = lunes.add(const Duration(days: 6));

      return '${lunes.day} - ${domingo.day} '
          '${obtenerMes(lunes)} '
          '${lunes.year}';
    }

    if (periodo == 'Mes') {
      return '${obtenerMes(fechaSeleccionada)} '
          '${fechaSeleccionada.year}';
    }

    return '';
  }

//obtener inicio y fin
Map<String, DateTime> obtenerInicioFin(String periodo, DateTime fechaSeleccionada) {
    if (periodo == 'Dia') {
      DateTime inicio = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month,
        fechaSeleccionada.day,
      );

      DateTime fin = inicio.add(const Duration(days: 1));

      return {'inicio': inicio, 'fin': fin};
    }

    if (periodo == 'Semana') {
      DateTime inicio = obtenerLunes(fechaSeleccionada);

      DateTime fin = inicio.add(const Duration(days: 7));

      return {'inicio': inicio, 'fin': fin};
    }

    if (periodo == 'Mes') {
      DateTime inicio = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month,
        1,
      );

      DateTime fin = DateTime(
        fechaSeleccionada.year,
        fechaSeleccionada.month + 1,
        1,
      );

      return {'inicio': inicio, 'fin': fin};
    }

    return {};
  } 

//cambiar periodo
DateTime cambiarPeriodo(
  String periodo,
  DateTime fechaSeleccionada,
  int cantidad,
)
{
  if(periodo == 'Dia') {
    return fechaSeleccionada.add(Duration(days: cantidad));
  }
  if(periodo == 'Semana') {
    return fechaSeleccionada.add(Duration(days: cantidad * 7));
  }
  if(periodo == 'Mes') {
    return DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month + cantidad,
      fechaSeleccionada.day,
    );
  }
  return fechaSeleccionada;
}