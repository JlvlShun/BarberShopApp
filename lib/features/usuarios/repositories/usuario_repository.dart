import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/usuario.dart';

class UsuarioRepository {
  final FirebaseFirestore _baseDatos;
  UsuarioRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _baseDatos.collection('usuarios');

  Stream<Usuario?> obtenerUsuarioActual(String uid) {
    return _coleccion.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Usuario.fromMap(doc.data()!, doc.id);
    });
  }

  Future<List<Usuario>> obtenerListaUsuarios() async {
    final snapshot = await _coleccion.get();
    return snapshot.docs
        .map((doc) => Usuario.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<String?> obtenerNombreUsuarioPorId(String uid) async {
    try {
      final doc = await _coleccion.doc(uid).get();
      if (!doc.exists) {
        return null;
      }
      final datos = doc.data() as Map<String, dynamic>;
      return datos['nombre'] as String?;
    } catch (error) {
      return null;
    }
  }

  Future<List<Usuario>> obtenerUsuariosPorRol(Rol rol) async {
    final snapshot = await _coleccion
        .where('roles', arrayContains: rol.name)
        .get();
    return snapshot.docs
        .map((doc) => Usuario.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> cambiarEstadoUsuario(String uid, bool estaActivo) =>
      _coleccion.doc(uid).update({'estaActivo': estaActivo});

  Future<void> cambiarPorcentajeComisionUsuario(String uid, int porcentaje) =>
      _coleccion.doc(uid).update({'porcentajeComision': porcentaje});

  Future<void> cambiarRolesUsuario(String uid, List<Rol> roles) => _coleccion
      .doc(uid)
      .update({'roles': roles.map((rol) => rol.name).toList()});
}
