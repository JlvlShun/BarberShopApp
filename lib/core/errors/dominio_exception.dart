class DominioException implements Exception {
  final String mensaje;
  const DominioException(this.mensaje);

  @override
  String toString() => mensaje;
}

int validarPositivo(int valor, String campo) {
  if (valor <= 0) throw DominioException('$campo debe ser mayor que 0');
  return valor;
}
