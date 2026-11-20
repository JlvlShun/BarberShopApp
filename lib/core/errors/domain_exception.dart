class DomainException implements Exception {
  final String mensaje;
  const DomainException(this.mensaje);

  @override
  String toString() => mensaje;
}

int validarPositivo(int valor, String campo) {
  if (valor <= 0) throw DomainException('$campo debe ser mayor que 0');
  return valor;
}
