import 'package:barbershop_app/features/catalogo/models/producto.dart';
import 'package:barbershop_app/features/catalogo/models/servicio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CatalogoRepository {
  final FirebaseFirestore _baseDatos;
  CatalogoRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _productos =>
      _baseDatos.collection('productos');
  CollectionReference<Map<String, dynamic>> get _servicios =>
      _baseDatos.collection('servicios');

  Stream<List<Servicio>> obtenerServiciosActivos() => _servicios
      .where('esActivo', isEqualTo: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Servicio.fromMap(doc.data(), doc.id))
            .toList(),
      );

  Stream<List<Producto>> obtenerProductosActivos() => _productos
      .where('esActivo', isEqualTo: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Producto.fromMap(doc.data(), doc.id))
            .toList(),
      );

  Future<void> guardarProducto(Producto producto) => _productos
      .doc(producto.id.isEmpty ? null : producto.id)
      .set(producto.toMap());

  Future<void> guardarServicio(Servicio servicio) => _servicios
      .doc(servicio.id.isEmpty ? null : servicio.id)
      .set(servicio.toMap());

  Future<void> cambiarActivoProducto(String id, bool activo) =>
      _productos.doc(id).update({'esActivo': activo});

  Future<void> cambiarActivoServicio(String id, bool activo) =>
      _servicios.doc(id).update({'esActivo': activo});
}
