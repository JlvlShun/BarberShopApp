import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/servicio.dart';

class ServicioRepository {
  final FirebaseFirestore _baseDatos;
  ServicioRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccionServicios =>
      _baseDatos.collection('servicios');

  //Servicio
  Future<List<Servicio>> obtenerListaServicios() async {
    final snapshot = await _coleccionServicios.orderBy('nombre').get();
    return snapshot.docs.map((d) => Servicio.fromMap(d.data(), d.id)).toList();
  }

  Future<void> crearServicio(Servicio servicio) =>
      _coleccionServicios.add(servicio.toMap());

  Future<void> cambiarPrecioServicio(String uid, double precio) =>
      _coleccionServicios.doc(uid).update({'precio': precio});

}
