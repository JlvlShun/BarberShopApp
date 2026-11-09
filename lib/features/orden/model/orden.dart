import 'package:barbershop_app/features/producto/models/producto.dart';
import 'package:barbershop_app/features/servicios/models/servicio.dart';

class Orden {
  final String id;
  final List<Producto>? productosVendidos;
  final List<Servicio>? serviciosRealizados;
  final int montoTotal;

  Orden({
    required this.id,
    this.productosVendidos,
    this.serviciosRealizados,
    int? montoTotal,
    
  }): montoTotal = montoTotal ?? sumaMontoTotal(productosVendidos, serviciosRealizados);

  static int sumaMontoTotal(List<Producto>? productos, List<Servicio>? servicios) {
    int totalProductos = (productos ?? []).fold(
      0,
      (suma, producto) => suma + producto.precio,
    );

    int totalServicios = (servicios ?? []).fold(
      0,
      (suma, servicio) => suma + servicio.precio,
    );

    return totalServicios + totalProductos;
  }
factory Orden.fromMap(Map<String, dynamic> map, String id) {
  return Orden(
    id: id,
    productosVendidos: (map['productosVendidos'] as List?)
        ?.map((p) => Producto.fromMap(p, p['id']))
        .toList(),
    serviciosRealizados: (map['serviciosRealizados'] as List?)
        ?.map((s) => Servicio.fromMap(s, s['id']))
        .toList(),
    montoTotal: (map['montoTotal'] as num?)?.toInt(),
  );
}

  Map<String, dynamic> toMap() {
    return {
      'productosVendidos': productosVendidos
          ?.map((producto) => producto.toMap())
          .toList(),
      'serviciosRealizados': serviciosRealizados
          ?.map((servicio) => servicio.toMap())
          .toList(),
      'montoTotal': montoTotal,
    };
  }
}
