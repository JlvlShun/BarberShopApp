
import 'package:barbershop_app/features/servicios/models/servicio.dart';

class DetalleServicio {
  final String id;
  final double montoTotal;
  final double comision;
  final List<Servicio> items;

  const DetalleServicio({
    required this.id,
    required this.montoTotal,
    required this.comision,
    required this.items

  });

  factory DetalleServicio.fromMap(Map<String, dynamic> map, String id){
    return DetalleServicio(
      id: id,
      montoTotal: map['montoTotal'],
      comision: map['comision'],
      items: map['items'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'montoTotal': montoTotal,
      'comision': comision,
      'items': items,
    };
  }




}