
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/orden.dart';

class OrdenRepository {
  final FirebaseFirestore _baseDatos;

  OrdenRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _baseDatos.collection('ordenes');

  Future<Orden?> obtenerOrden(String id) async {
    final doc = await _coleccion.doc(id).get();

    if (!doc.exists) {
      return null;
    }

    return Orden.fromMap(doc.data()!, doc.id);
  }

  Future<String> crearOrden(Orden orden) async {
    final doc = await _coleccion.add(orden.toMap());

    return doc.id;
  }

  Future<void> actualizarOrden(Orden orden) async {
    await _coleccion.doc(orden.id).update(orden.toMap());
  }
}
