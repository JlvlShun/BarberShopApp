import 'package:barbershop_app/core/errors/domain_exception.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../caja/models/caja.dart';

class TransaccionRepository {
  final FirebaseFirestore _baseDatos;
  TransaccionRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _transacciones =>
      _baseDatos.collection('transacciones');
  CollectionReference<Map<String, dynamic>> get _cajas =>
      _baseDatos.collection('cajas');
  CollectionReference<Map<String, dynamic>> get _ordenes =>
      _baseDatos.collection('ordenes');
  CollectionReference<Map<String, dynamic>> get _citas =>
      _baseDatos.collection('citas');

  Future<Transaccion> registrarCobro({
    required String idOrden,
    required String idUsuario,
    required MetodoPago metodoPago,
    List<ItemProducto> productosAgregados = const [],
  }) {
    return _baseDatos.runTransaction((trans) async {
      final ordenRef = _ordenes.doc(idOrden);
      final ordenSnap = await trans.get(ordenRef);
      if (!ordenSnap.exists) {
        throw DomainException('La orden no existe');
      }
      final orden = Orden.fromMap(ordenSnap.data()!, ordenSnap.id);

      if (orden.estado != EstadoOrden.pendiente) {
        throw const DomainException('La orden ya fue procesada');
      }

      DocumentSnapshot<Map<String, dynamic>>? citaSnap;
      if (orden.citaId != null) {
        citaSnap = await trans.get(_citas.doc(orden.citaId!));
      }

      final productosFinales = [...orden.productos, ...productosAgregados];

      final datosActualizados = {
        ...ordenSnap.data()!,
        'productos': productosFinales.map((p) => p.toMap()).toList(),
      };

      final ordenActualizada = Orden.fromMap(datosActualizados, orden.id);

      final fecha = DateTime.now();
      final idCaja = Caja.idPara(fecha);
      final transRef = _transacciones.doc();

      final transaccion = Transaccion.cobroDeOrden(
        id: transRef.id,
        orden: ordenActualizada,
        idCaja: idCaja,
        idUsuario: idUsuario,
        metodoPago: metodoPago,
        fecha: fecha,
      );

      trans.update(ordenRef, {
        'estado': EstadoOrden.pagada.name,
        'productos': datosActualizados['productos'],
        'montoTotal': ordenActualizada.montoTotal,
      });
      if (citaSnap != null && citaSnap.exists) {
        trans.update(citaSnap.reference, {
          'estado': EstadoCita.completada.name,
        });
      }
      trans.set(transRef, transaccion.toMap());
      trans.set(
        _cajas.doc(idCaja),
        Caja.incrementosPara(transaccion),
        SetOptions(merge: true),
      );
      return transaccion;
    });
  }

  Future<Transaccion> registrarEgreso({
    required String idUsuario,
    required MetodoPago metodoPago,
    required int monto,
    required String concepto,
  }) async {
    final fecha = DateTime.now();
    final idCaja = Caja.idPara(fecha);
    final transRef = _transacciones.doc();

    final transaccion = Transaccion.egreso(
      id: transRef.id,
      idCaja: idCaja,
      idUsuario: idUsuario,
      metodoPago: metodoPago,
      fecha: fecha,
      concepto: concepto,
      monto: monto,
    );

    final batch = _baseDatos.batch();

    batch.set(transRef, transaccion.toMap());

    batch.set(
      _cajas.doc(idCaja),
      Caja.incrementosPara(transaccion),
      SetOptions(merge: true),
    );
    await batch.commit();
    return transaccion;
  }

  Future<Transaccion> registrarReembolso({
    required String idTransaccionOriginal,
    required String idUsuario,
    String? concepto,
    bool anularOrden = true,
  }) {
    return _baseDatos.runTransaction((trans) async {
      final originalRef = _transacciones.doc(idTransaccionOriginal);
      final reembolsoRef = _transacciones.doc(
        'reembolso_$idTransaccionOriginal',
      );
      final originalSnap = await trans.get(originalRef);
      final reembolsoSnap = await trans.get(reembolsoRef);

      if (!originalSnap.exists) {
        throw const DomainException('La transaccion original no existe');
      }
      if (reembolsoSnap.exists) {
        throw const DomainException('Esta transacción ya fue reembolsada');
      }
      final original = Transaccion.fromMap(
        originalSnap.data()!,
        originalSnap.id,
      );
      final fecha = DateTime.now();
      final idCaja = Caja.idPara(fecha);
      final reembolso = Transaccion.reembolsoDe(
        original,
        id: reembolsoRef.id,
        idCaja: idCaja,
        idUsuario: idUsuario,
        fecha: fecha,
        concepto: concepto,
      );

      trans.set(reembolsoRef, reembolso.toMap());
      trans.set(
        _cajas.doc(idCaja),
        Caja.incrementosPara(reembolso),
        SetOptions(merge: true),
      );

      if (anularOrden && original.idOrden != null) {
        trans.update(_ordenes.doc(original.idOrden!), {
          'estado': EstadoOrden.anulada.name,
        });
      }
      return reembolso;
    });
  }

  Future<Transaccion?> obtenerPorId(String id) async {
    final snap = await _transacciones.doc(id).get();
    if (!snap.exists) return null;
    return Transaccion.fromMap(snap.data()!, snap.id);
  }

  List<Transaccion> _aLista(QuerySnapshot<Map<String, dynamic>> snap) {
    return snap.docs.map((d) => Transaccion.fromMap(d.data(), d.id)).toList();
  }

  Stream<List<Transaccion>> observarPorCaja(String idCaja) {
    return _transacciones
        .where('idCaja', isEqualTo: idCaja)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map(_aLista);
  }

  Stream<List<Transaccion>> observarPorMes(int anio, int mes) =>
      observarPorCaja(Caja.idPara(DateTime(anio, mes)));

  Stream<List<Transaccion>> observarPorUsuario(
    String idUsuario, {
    DateTime? mes,
    int? limite,
  }) {
    Query<Map<String, dynamic>> query = _transacciones.where(
      'idUsuario',
      isEqualTo: idUsuario,
    );
    if (mes != null) {
      final inicio = DateTime(mes.year, mes.month);
      final fin = DateTime(mes.year, mes.month + 1);
      query = query
          .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
          .where('fecha', isLessThan: Timestamp.fromDate(fin));
    }
    query = query.orderBy('fecha', descending: true);
    if (limite != null) query = query.limit(limite);
    return query.snapshots().map(_aLista);
  }

  Stream<List<Transaccion>> observarPorRango(DateTime inicio, DateTime fin) {
    return _transacciones
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
        .where('fecha', isLessThan: Timestamp.fromDate(fin))
        .orderBy('fecha', descending: true)
        .snapshots()
        .map(_aLista);
  }
}
