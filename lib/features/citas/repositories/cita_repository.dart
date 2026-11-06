import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cita.dart';

class CitaRepository {
  final FirebaseFirestore _baseDatos;
  CitaRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      _baseDatos.collection('citas');

  Stream<List<Cita>> obtenerCitas() {
    return _coleccion
        .orderBy('fecha', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Cita.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Cita>> obtenerCitasPorUsuario({required String uid}) {
    return _coleccion
        .where('idBarbero', isEqualTo: uid)
        .orderBy('fecha', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Cita.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<Cita?> obtenerProximaCita({required String uid}) {
    return _coleccion
        .where('estado', isEqualTo: EstadoCita.pendiente.name)
        .where('idBarbero', isEqualTo: uid)
        .orderBy('fecha', descending: false)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return null;
          final doc = snapshot.docs.first;
          return Cita.fromMap(doc.data(), doc.id);
        });
  }

  Stream<List<Cita>> obtenerCitasCompletadas() {
    return _coleccion
        .where('estado', isEqualTo: EstadoCita.completada.name)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Cita.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> crearNuevaCita(Cita cita) => _coleccion.add(cita.toMap());

  Future<Cita?> buscarCitaIncidente({
    required String idBarbero,
    required DateTime fecha,
  }) async {
    final timestampBusqueda = Timestamp.fromDate(fecha);
    final querySnapshot = await _coleccion
        .where('idBarbero', isEqualTo: idBarbero)
        .where('fecha', isEqualTo: timestampBusqueda)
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
    'fecha': fecha,
    'idBarbero': barbero.id,
    'nombreBarbero': barbero.nombre,
  });

  Future<void> actualizarEstadoCita(String id, EstadoCita estado) =>
      _coleccion.doc(id).update({'estado': estado.name});
}
