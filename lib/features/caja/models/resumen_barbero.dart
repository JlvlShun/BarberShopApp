class ResumenBarbero {
  final String nombre;
  final int totalCortes;
  final double porcentajeComision;

  const ResumenBarbero({
    required this.nombre,
    required this.totalCortes,
    required this.porcentajeComision,
  });

  double get comision => totalCortes * porcentajeComision / 100;
}
