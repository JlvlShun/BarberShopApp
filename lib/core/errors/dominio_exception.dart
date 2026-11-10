class DominioException implements Exception {
  final String mensaje;
  const DominioException(this.mensaje);

  @override
  String toString() => mensaje;
}
