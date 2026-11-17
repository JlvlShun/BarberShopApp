import 'package:cloud_firestore/cloud_firestore.dart';

import '../../transacciones/models/transaccion.dart';

class Caja {
  final String id;
  final String periodo;
  final int totalGeneral;
  final Map<MetodoPago, int> totalesPorMetodoPago;
  final Map<TipoTransaccion, int> totalesPorTipo;
  final int cantidadTransacciones;
  final DateTime? actualizadoEn;

  const Caja({
    required this.id,
    required this.periodo,
    required this.totalGeneral,
    required this.totalesPorMetodoPago,
    required this.totalesPorTipo,
    required this.cantidadTransacciones,
    this.actualizadoEn,
  });

  int totalPorMetodo(MetodoPago metodo) => totalesPorMetodoPago[metodo] ?? 0;
  int totalPorTipo(TipoTransaccion tipo) => totalesPorTipo[tipo] ?? 0;

  int get totalIngresos => totalPorTipo(TipoTransaccion.ingreso);
  int get totalEgresos => totalPorTipo(TipoTransaccion.egreso).abs();
  int get totalReembolsos => totalPorTipo(TipoTransaccion.reembolso).abs();
  int get totalEfectivo => totalPorMetodo(MetodoPago.efectivo);
  int get totalDebito => totalPorMetodo(MetodoPago.debito);
  int get totalTransferencia => totalPorMetodo(MetodoPago.transferencia);

  static String periodoPara(DateTime fecha) =>
      '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}';

  static String idPara(DateTime fecha) => 'caja_${periodoPara(fecha)}';

  static Map<String, dynamic> incrementosPara(Transaccion t) {
    return {
      'periodo': periodoPara(t.fecha),
      'totalGeneral': FieldValue.increment(t.monto),
      'totalesPorMetodo': {t.metodoPago.name: FieldValue.increment(t.monto)},
      'totalesPorTipo': {t.tipoTransaccion.name: FieldValue.increment(t.monto)},
      'cantidadTransacciones': FieldValue.increment(1),
      'actualizadoEn': FieldValue.serverTimestamp(),
    };
  }

  factory Caja.fromMap(Map<String, dynamic> map, String id) {
    return Caja(
      id: id,
      periodo: map['periodo'] as String,
      totalGeneral: (map['totalGeneral'] as num?)?.toInt() ?? 0,
      totalesPorMetodoPago: _leerTotales(
        map['totalesPorMetodo'],
        MetodoPago.values,
      ),
      totalesPorTipo: _leerTotales(
        map['totalesPorTipo'],
        TipoTransaccion.values,
      ),
      cantidadTransacciones:
          (map['cantidadTransacciones'] as num?)?.toInt() ?? 0,
      actualizadoEn: (map['actualizadoEn'] as Timestamp?)?.toDate(),
    );
  }

  static Map<T, int> _leerTotales<T extends Enum>(
    Object? raw,
    List<T> valores,
  ) {
    final datos = raw is Map ? raw : const {};
    return {for (final v in valores) v: (datos[v.name] as num?)?.toInt() ?? 0};
  }
}
