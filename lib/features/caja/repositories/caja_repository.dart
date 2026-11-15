import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/caja.dart';

class CajaRepository {
  final FirebaseFirestore _baseDatos;
  CajaRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _cajas =>
      _baseDatos.collection('cajas');

  Future<Caja?> obtenerCaja(String idCaja) async {
    final snap = await _cajas.doc(idCaja).get();
    if (!snap.exists) return null;
    return Caja.fromMap(snap.data()!, snap.id);
  }

  Caja _vacia(String idCaja, DateTime fecha) {
    return Caja(
      id: idCaja,
      periodo: Caja.periodoPara(fecha),
      totalGeneral: 0,
      totalesPorMetodoPago: const {},
      totalesPorTipo: const {},
      cantidadTransacciones: 0,
    );
  }

  Future<Caja> obtenerCajaActual() async {
    final ahora = DateTime.now();
    final idCaja = Caja.idPara(ahora);
    return await obtenerCaja(idCaja) ?? _vacia(idCaja, ahora);
  }

  Future<Caja?> obtenerPorPeriodo(int anio, int mes) =>
      obtenerCaja(Caja.idPara(DateTime(anio, mes)));

  Stream<Caja?> observarCaja(String idCaja) {
    return _cajas.doc(idCaja).snapshots().map((snap) {
      if (!snap.exists) return null;
      return Caja.fromMap(snap.data()!, snap.id);
    });
  }

  Future<List<Caja>> listarCajas({int limite = 12}) async {
    final snap = await _cajas
        .orderBy('periodo', descending: true)
        .limit(limite)
        .get();
    return snap.docs.map((d) => Caja.fromMap(d.data(), d.id)).toList();
  }
}
