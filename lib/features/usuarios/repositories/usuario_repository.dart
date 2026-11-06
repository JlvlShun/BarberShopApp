import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/usuario.dart';

/* NOTAS:
  La clase UsuarioRepository contiene los métodos CRUD para la base de datos en cuanto a usuarios se refiere.
  Utiliza la instancia de FirebaseFirestore en su constructor obtenida de firebase_providers.dart en el core.
  _colección referencia a la colección 'usuarios' de firestore.
  Para las consultas a datos en tiempo real como obtenerUsuarioActual se utiliza Stream.
  Las consultas que se ejecutan solo una vez y devuelven datos utilizan Future
  Los metodos que ejecutan cambios sin esperar datos de vuelta usan Future también
  Si se requiere mantener una lista en actualizada en tiempo real, cambiar Future por Stream

  Ejemplo de cambio en obtenerListaBarberos:

    Stream<List<Usuario>> obtenerListaBarberos() {
      return _coleccion
          .where('rol', isEqualTo: Rol.barbero.name)
          .snapshots()
          .map((s) => s.docs.map((d) => Usuario.fromMap(d.data(), d.id)).toList()
      );
    }

    Cambiar en usuario_providers el Provider a:

    final listaBarberosProvider = Streamprovider.autoDispose<List<Usuario>>(
      (ref) => ref.watch(usuarioRepositoryProvider).obtenerListabarberos(),
    );
*/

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
    return snapshot.docs.map((d) => Usuario.fromMap(d.data(), d.id)).toList();
  }

  Future<List<Usuario>> obtenerListaAdmins() async {
    final snapshot = await _coleccion
        .where('rol', isEqualTo: Rol.admin.name)
        .get();
    return snapshot.docs.map((d) => Usuario.fromMap(d.data(), d.id)).toList();
  }

  Future<List<Usuario>> obtenerListaCajeros() async {
    final snapshot = await _coleccion
        .where('rol', isEqualTo: Rol.cajero.name)
        .get();
    return snapshot.docs.map((d) => Usuario.fromMap(d.data(), d.id)).toList();
  }

  Future<List<Usuario>> obtenerListaBarberos() async {
    final snapshot = await _coleccion
        .where('rol', isEqualTo: Rol.barbero.name)
        .get();
    return snapshot.docs.map((d) => Usuario.fromMap(d.data(), d.id)).toList();
  }

  Future<void> crearNuevoUsuario(Usuario usuario) =>
      _coleccion.add(usuario.toMap());

  Future<void> cambiarEstadoUsuario(String uid, bool estaActivo) =>
      _coleccion.doc(uid).update({'estaActivo': estaActivo});

  Future<void> cambiarPorcentajeComisionUsuario(String uid, double comision) =>
      _coleccion.doc(uid).update({'porcentajeComision': comision});
}
