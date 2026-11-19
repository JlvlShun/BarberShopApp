import '../../../../core/errors/domain_exception.dart';

class Producto {
  final String id;
  final String nombre;
  final int precio;
  final bool esActivo;

  Producto({
    required this.id,
    required this.nombre,
    required int precio,
    this.esActivo = true,
  }) : precio = validarPositivo(precio, 'El precio del producto');

  factory Producto.fromMap(Map<String, dynamic> map, String id) => Producto(
    id: id,
    nombre: map['nombre'] as String,
    precio: (map['precio'] as num).toInt(),
    esActivo: map['esActivo'] as bool? ?? true,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'precio': precio,
    'esActivo': esActivo,
  };
}