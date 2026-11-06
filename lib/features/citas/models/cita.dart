import 'package:cloud_firestore/cloud_firestore.dart';

enum EstadoCita { pendiente, completada, cobrada, cancelada }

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
      idBarbero: map['idBarbero'],
      nombreBarbero: map['nombreBarbero'],
      nombreCliente: map['nombreCliente'],
      fecha: (map['fecha'] as Timestamp).toDate(),
      estado: EstadoCita.values.byName(map['estado']),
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
