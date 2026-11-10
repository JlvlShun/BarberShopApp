import '../../../core/errors/dominio_exception.dart';

enum Rol { admin, barbero, cajero }

class Usuario {
  final String id;
  final String nombre;
  final String correo;
  final List<Rol> roles;
  final bool estaActivo;
  final int porcentajeComision;

  Usuario({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.roles,
    this.estaActivo = true,
    required this.porcentajeComision,
  }) {
    if (roles.isEmpty) {
      throw const DominioException('El usuario debe tener al menos un rol');
    }
    if (porcentajeComision < 0 || porcentajeComision > 100) {
      throw const DominioException(
        'La comisión debe ser un valor entre 0 y 100',
      );
    }
    if (roles.contains(Rol.barbero) && porcentajeComision == 0) {
      throw const DominioException(
        'Un barbero debe tener una comisión mayor a 0',
      );
    }
  }

  bool get esAdmin => roles.contains(Rol.admin);
  bool get atiendeCitas => roles.contains(Rol.barbero);
  bool get puedeCobrar => roles.contains(Rol.cajero) || esAdmin;
  bool get puedeVerTodasLasCitas => esAdmin;
  bool get puedeVerReportes => esAdmin;
  bool get puedeRegistrarEgresos => esAdmin;
  bool get puedeEditarCatalogo => esAdmin;

  factory Usuario.fromMap(Map<String, dynamic> map, String id) {
    return Usuario(
      id: id,
      nombre: map['nombre'] as String,
      correo: map['correo'] as String,
      roles: (map['roles'] as List)
          .map((rol) => Rol.values.byName(rol as String))
          .toList(),
      estaActivo: map['estaActivo'] as bool? ?? true,
      porcentajeComision: map['porcentajeComision'] is int
          ? map['porcentajeComision']
          : (map['porcentajeComision'] as num).round(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'correo': correo,
      'roles': roles.map((rol) => rol.name).toList(),
      'estaActivo': estaActivo,
      'porcentajeComision': porcentajeComision,
    };
  }
}
