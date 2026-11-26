import 'package:barbershop_app/core/errors/domain_exception.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cita.dart';

class CitaRepository {
  final FirebaseFirestore _baseDatos;
  CitaRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _baseDatos.collection('citas');

  List<Cita> _mapear(QuerySnapshot<Map<String, dynamic>> snapshot) =>
      snapshot.docs.map((doc) => Cita.fromMap(doc.data(), doc.id)).toList();

  Stream<List<Cita>> obtenerCitas({DateTime? desde, DateTime? hasta}) {
    Query<Map<String, dynamic>> query = _coleccion;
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

  Stream<List<Cita>> obtenerCitasPorUsuario({
    required String uid,
    DateTime? desde,
    DateTime? hasta,
  }) {
    Query<Map<String, dynamic>> query = _coleccion.where(
      'idBarbero',
      isEqualTo: uid,
    );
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

  Stream<Cita?> obtenerProximaCita({required String uid}) {
    return _coleccion
        .where('estado', isEqualTo: EstadoCita.pendiente.name)
        .where('idBarbero', isEqualTo: uid)
        .orderBy('fecha')
        .limit(1)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.isEmpty
              ? null
              : Cita.fromMap(
                  snapshot.docs.first.data(),
                  snapshot.docs.first.id,
                ),
        );
  }

  Future<void> crearNuevaCita(Cita cita) => _coleccion.add(cita.toMap());

  Future<Cita?> buscarCitaIncidente({
    required String idBarbero,
    required DateTime fecha,
  }) async {
    final querySnapshot = await _coleccion
        .where('idBarbero', isEqualTo: idBarbero)
        .where('fecha', isEqualTo: Timestamp.fromDate(fecha))
        .where('estado', isEqualTo: EstadoCita.pendiente.name)
        .limit(1)
        .get();
    if (querySnapshot.docs.isEmpty) {
      return null;
    }
    final doc = querySnapshot.docs.first;
    return Cita.fromMap(doc.data(), doc.id);
  }

  Future<void> actualizarDatosCita(
    String id,
    String nombreCliente,
    DateTime fecha,
    Usuario barbero,
  ) => _coleccion.doc(id).update({
    'nombreCliente': nombreCliente,
    'fecha': Timestamp.fromDate(fecha),
    'idBarbero': barbero.id,
    'nombreBarbero': barbero.nombre,
  });

  Future<void> actualizarEstadoCita(String id, EstadoCita estado) {
    if (estado == EstadoCita.completada || estado == EstadoCita.realizada) {
      throw const DomainException(
        'El cierre y cobro de la cita deben registrarse mediante una orden',
      );
    }
    return _coleccion.doc(id).update({'estado': estado.name});
  }
}
