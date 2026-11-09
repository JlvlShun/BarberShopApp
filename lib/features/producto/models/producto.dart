class Producto {
  final String id;
  final String nombre;
  final int precio;

  const Producto({
    required this.id,
    required this.nombre,
    required this.precio,
  });

  factory Producto.fromMap(Map<String, dynamic> map, String id) {
    return Producto(
      id: id,
      nombre: map['nombre'],
      precio: (map['precio'] as num).toInt()
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio
    };
  }
}