import 'package:cloud_firestore/cloud_firestore.dart';

enum EstadoCita { pendiente, realizada, completada, cancelada }

class Cita {
  final String id;
  final String idBarbero;
  final String nombreBarbero;
  final String nombreCliente;
  final DateTime fecha;
  final EstadoCita estado;

  const Cita({
    required this.id,
    required this.idBarbero,
    required this.nombreBarbero,
    required this.nombreCliente,
    required this.fecha,
    this.estado = EstadoCita.pendiente,
  });

  factory Cita.fromMap(Map<String, dynamic> map, String id) {
    return Cita(
      id: id,
      idBarbero: map['idBarbero'] as String,
      nombreBarbero: map['nombreBarbero'] as String,
      nombreCliente: map['nombreCliente'] as String,
      fecha: (map['fecha'] as Timestamp).toDate(),
      estado: EstadoCita.values.byName(map['estado'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idBarbero': idBarbero,
      'nombreBarbero': nombreBarbero,
      'nombreCliente': nombreCliente,
      'fecha': Timestamp.fromDate(fecha),
      'estado': estado.name,
    };
  }
}
