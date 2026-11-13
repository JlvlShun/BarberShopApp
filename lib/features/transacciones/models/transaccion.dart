import 'package:barbershop_app/core/errors/dominio_exception.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum MetodoPago { efectivo, debito, transferencia }

enum TipoTransaccion { ingreso, egreso, reembolso }

class Transaccion {
  final String id;
  final String? idOrden;
  final String idCaja;
  final String idUsuario;
  final MetodoPago metodoPago;
  final TipoTransaccion tipoTransaccion;
  final DateTime fecha;
  final String concepto;
  final int monto;
  final String? idTransaccionOriginal;

  Transaccion({
    required this.id,
    this.idOrden,
    required this.idCaja,
    required this.idUsuario,
    required this.metodoPago,
    required this.tipoTransaccion,
    required this.fecha,
    required this.concepto,
    required this.monto,
    this.idTransaccionOriginal,
  }) {
    if (idCaja.isEmpty) {
      throw const DominioException('La transacción debe tener una caja');
    }
    if (concepto.trim().isEmpty) {
      throw const DominioException('La transacción debe tener un concepto');
    }
    if (monto == 0) {
      throw const DominioException('El monto no puede ser cero');
    }
    switch (tipoTransaccion) {
      case TipoTransaccion.ingreso:
        if (monto < 0) {
          throw const DominioException('Un ingreso debe tener monto positivo');
        }
      case TipoTransaccion.egreso:
        if (monto > 0) {
          throw const DominioException('Un egreso debe tener monto negativo');
        }
      case TipoTransaccion.reembolso:
        if (monto > 0) {
          throw const DominioException(
            'Un reembolso debe tener monto negativo',
          );
        }
        if (idTransaccionOriginal == null) {
          throw const DominioException(
            'Un reembolso debe indicar la transacción original',
          );
        }
    }
  }

  factory Transaccion.cobroDeOrden({
    required String id,
    required Orden orden,
    required String idCaja,
    required String idUsuario,
    required MetodoPago metodoPago,
    required DateTime fecha,
  }) {
    if (orden.estado != EstadoOrden.pendiente) {
      throw const DominioException('Solo se pueden cobrar órdenes pendientes');
    }
    final cliente = orden.nombreCliente;
    return Transaccion(
      id: id,
      idOrden: orden.id,
      idCaja: idCaja,
      idUsuario: idUsuario,
      metodoPago: metodoPago,
      tipoTransaccion: TipoTransaccion.ingreso,
      fecha: fecha,
      concepto: cliente == null || cliente.isEmpty
          ? 'Cobro de orden'
          : 'Cobro de orden - $cliente',
      monto: orden.montoTotal,
    );
  }

  factory Transaccion.egreso({
    required String id,
    required String idCaja,
    required String idUsuario,
    required MetodoPago metodoPago,
    required DateTime fecha,
    required String concepto,
    required int monto,
  }) {
    return Transaccion(
      id: id,
      idCaja: idCaja,
      idUsuario: idUsuario,
      metodoPago: metodoPago,
      tipoTransaccion: TipoTransaccion.egreso,
      fecha: fecha,
      concepto: concepto,
      monto: -validarPositivo(monto, 'El monto del egreso'),
    );
  }

  factory Transaccion.reembolsoDe(
    Transaccion original, {
    required String id,
    required String idCaja,
    required String idUsuario,
    required DateTime fecha,
    String? concepto,
  }) {
    if (original.tipoTransaccion != TipoTransaccion.ingreso) {
      throw const DominioException('Solo se puede reembolsar un ingreso');
    }
    return Transaccion(
      id: id,
      idOrden: original.idOrden,
      idCaja: idCaja,
      idUsuario: idUsuario,
      metodoPago: original.metodoPago,
      tipoTransaccion: TipoTransaccion.reembolso,
      fecha: fecha,
      concepto: concepto ?? 'Reembolso: ${original.concepto}',
      monto: -original.monto,
      idTransaccionOriginal: original.id,
    );
  }

  factory Transaccion.fromMap(Map<String, dynamic> map, String id) {
    return Transaccion(
      id: id,
      idOrden: map['idOrden'] as String?,
      idCaja: map['idCaja'] as String,
      idUsuario: map['idUsuario'] as String,
      metodoPago: MetodoPago.values.byName(map['metodoPago'] as String),
      tipoTransaccion: TipoTransaccion.values.byName(
        map['tipoTransaccion'] as String,
      ),
      fecha: (map['fecha'] as Timestamp).toDate(),
      concepto: map['concepto'] as String,
      monto: (map['monto'] as num).toInt(),
      idTransaccionOriginal: map['idTransaccionOriginal'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idOrden': idOrden,
      'idCaja': idCaja,
      'idUsuario': idUsuario,
      'metodoPago': metodoPago.name,
      'tipoTransaccion': tipoTransaccion.name,
      'fecha': Timestamp.fromDate(fecha),
      'concepto': concepto,
      'monto': monto,
      'idTransaccionOriginal': idTransaccionOriginal,
    };
  }
}
