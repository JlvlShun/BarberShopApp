const _dias = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sabado',
  'Domingo',
];

const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

String formatearHora(DateTime fecha) =>
    '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';

String formatearDia(DateTime fecha) =>
    '${_dias[fecha.weekday - 1]} ${fecha.day} ${_meses[fecha.month - 1]}';

String formatearFechaCorta(DateTime fecha) =>
    '${fecha.day} ${_meses[fecha.month - 1]}';

String formatearMonto(String monto) {
  final esNegativo = monto.trim().startsWith('-');
  final soloDigitos = monto.replaceAll(RegExp(r'[^0-9]'), '');
  if (soloDigitos.isEmpty) return '\$0';
  final numeroLimpio = int.parse(soloDigitos).toString();

  final conPuntos = numeroLimpio.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]}.',
  );

  return '${esNegativo ? '-' : ''}\$$conPuntos';
}

bool mismoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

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

String obtenerTextoPeriodo(String periodo, DateTime fechaSeleccionada) {
  if (periodo == 'Dia') {
    return '${obtenerDiaSemana(fechaSeleccionada)} '
        '${fechaSeleccionada.day} '
        '${obtenerMes(fechaSeleccionada)} '
        '${fechaSeleccionada.year}';
  }

  if (periodo == 'Mes') {
    return '${obtenerMes(fechaSeleccionada)} '
        '${fechaSeleccionada.year}';
  }

  return '';
}

Map<String, DateTime> obtenerInicioFin(
  String periodo,
  DateTime fechaSeleccionada,
) {
  if (periodo == 'Dia') {
    DateTime inicio = DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month,
      fechaSeleccionada.day,
    );

    DateTime fin = inicio.add(const Duration(days: 1));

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

DateTime cambiarPeriodo(
  String periodo,
  DateTime fechaSeleccionada,
  int cantidad,
) {
  if (periodo == 'Dia') {
    return fechaSeleccionada.add(Duration(days: cantidad));
  }

  if (periodo == 'Mes') {
    return DateTime(
      fechaSeleccionada.year,
      fechaSeleccionada.month + cantidad,
      1,
    );
  }
  return fechaSeleccionada;
}
