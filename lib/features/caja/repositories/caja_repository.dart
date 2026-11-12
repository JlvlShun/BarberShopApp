import 'package:cloud_firestore/cloud_firestore.dart';

class CajaRepository {
  final FirebaseFirestore _baseDatos;
  CajaRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccion =>
  _baseDatos.collection('ventas');

  Stream<QuerySnapshot<Map<String, dynamic>>> obtenerVentasPorFecha(
    DateTime inicio,
    DateTime fin,
  )
  {
    return _coleccion
    .where('fechaHora', isGreaterThanOrEqualTo: inicio)
    .where('fechaHora', isLessThan: fin)
    .snapshots();
  }
}