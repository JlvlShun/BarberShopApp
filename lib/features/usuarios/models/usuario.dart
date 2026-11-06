enum Rol { admin, barbero, cajero }

class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final Rol rol;
  final bool estaActivo;
  final double porcentajeComision;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    this.estaActivo = true,
    this.porcentajeComision = 0.5,
  });

  factory Usuario.fromMap(Map<String, dynamic> map, String id) {
    return Usuario(
      id: id,
      nombre: map['nombre'],
      correo: map['correo'],
      rol: Rol.values.byName(map['rol']),
      estaActivo: map['estaActivo'] as bool,
      porcentajeComision:
          (map['porcentajeComision'] as num?)?.toDouble() ?? 0.5,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'rol': rol.name,
      'estaActivo': estaActivo,
      'porcentajeComision': porcentajeComision,
    };
  }
}
