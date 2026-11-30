import 'package:barbershop_app/core/errors/domain_exception.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../citas/models/cita.dart';

class OrdenRepository {
  final FirebaseFirestore _baseDatos;
  OrdenRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _ordenes =>
      _baseDatos.collection('ordenes');
  CollectionReference<Map<String, dynamic>> get _citas =>
      _baseDatos.collection('citas');

  List<Orden> _mapear(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      snapshot.docs.map((doc) => Orden.fromMap(doc.data(), doc.id)).toList();

  Stream<List<Orden>> obtenerOrdenesPendientes() => _ordenes
      .where('estado', isEqualTo: EstadoOrden.pendiente.name)
      .orderBy('fecha')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Orden.fromMap(doc.data(), doc.id))
            .toList(),
      );

  Stream<List<Orden>> obtenerOrdenes({DateTime? desde, DateTime? hasta}) {
    Query<Map<String, dynamic>> query = _ordenes;
    if (desde != null) {
      query = query.where(
        'fecha',
        isGreaterThanOrEqualTo: Timestamp.fromDate(desde),
      );
    }
    if (hasta != null) {
      query = query.where('fecha', isLessThan: Timestamp.fromDate(hasta));
    }

    return query.orderBy('fecha', descending: false).snapshots().map(_mapear);
  }

  Stream<Orden?> obtenerOrdenesProxima() => _ordenes
      .where('estado', isEqualTo: EstadoOrden.pendiente.name)
      .orderBy('fecha')
      .limit(1)
      .snapshots()
      .map(
        (s) => s.docs.isEmpty
            ? null
            : Orden.fromMap(s.docs.first.data(), s.docs.first.id),
      );

  Stream<Orden?> obtenerOrden(String id) => _ordenes
      .doc(id)
      .snapshots()
      .map((doc) => doc.exists ? Orden.fromMap(doc.data()!, doc.id) : null);

  Future<void> completarCita({
    required Cita cita,
    List<ItemProducto> productos = const [],
    required List<ItemServicio> servicios,
  }) async {
    final orden = Orden.crear(
      id: cita.id,
      citaId: cita.id,
      barberoId: cita.idBarbero,
      nombreCliente: cita.nombreCliente,
      productos: productos,
      servicios: servicios,
    );

    await _baseDatos.runTransaction((trans) async {
      final citaRef = _citas.doc(cita.id);
      final citaSnap = await trans.get(citaRef);
      if (!citaSnap.exists) throw const DomainException('La cita no existe');
      if (citaSnap.data()!['estado'] != EstadoCita.pendiente.name) {
        throw const DomainException('La cita ya no está pendiente');
      }
      trans.update(citaRef, {'estado': EstadoCita.completada.name});
      trans.set(_ordenes.doc(orden.id), orden.toMap());
    });
  }

  Future<String> crearVentaDirecta({
    required List<ItemProducto> productos,
    String? nombreCliente,
  }) async {
    final ref = _ordenes.doc();
    final orden = Orden.crear(
      id: ref.id,
      nombreCliente: nombreCliente,
      productos: productos,
    );
    await ref.set(orden.toMap());
    return ref.id;
  }

  Future<void> anularOrden(String id) async {
    await _baseDatos.runTransaction((trans) async {
      final ref = _ordenes.doc(id);
      final snapshot = await trans.get(ref);
      if (!snapshot.exists) throw DomainException('La orden no existe');
      if (snapshot.data()!['estado'] != EstadoOrden.pendiente.name) {
        throw const DomainException('Solo se pueden anular ordenes pendientes');
      }
      trans.update(ref, {'estado': EstadoOrden.anulada.name});
    });
  }
}
