class Servicio{
  final String id;
  final String nombre;
  final int precio;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.precio,
  });

  factory Servicio.fromMap(Map<String,dynamic> map, String id){
    return Servicio(
      id: id,
      nombre: map['nombre'],
      precio: (map['precio'] as num).toInt()
      ); 
  }

  Map<String, dynamic> toMap(){
    return{
      'nombre': nombre,
      'precio': precio
    };
  }
}

