class Servicio{
  final String id;
  final String nombre;
  final double precio;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.precio,
  });

  factory Servicio.fromMap(Map<String,dynamic> map, String id){
    return Servicio(
      id: id,
      nombre: map['nombre'],
      precio: (map['precio'] as num?)?.toDouble() ?? 0.0
      ); 
  }

  Map<String, dynamic> toMap(){
    return{
      'nombre': nombre,
      'precio': precio
    };
  }
}

