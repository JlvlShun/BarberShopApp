import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/producto.dart';

class ProductoRepository {
  final FirebaseFirestore _baseDatos;
  ProductoRepository(this._baseDatos);

  CollectionReference<Map<String, dynamic>> get _coleccionProductos =>
      _baseDatos.collection('productos');

  Future<List<Producto>> obtenerProductos() async {
    final snapshot = await _coleccionProductos.get();

    return snapshot.docs
        .map((d) => Producto.fromMap(d.data(), d.id))
        .toList();
  }

  Future<Producto?> obtenerProducto(String id) async {
    final doc = await _coleccionProductos.doc(id).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return Producto.fromMap(doc.data()!, doc.id);
  }

  Future<void> crearProducto(Producto producto) async {
    await _coleccionProductos.add(producto.toMap());
  }

  Future<void> actualizarProducto(Producto producto) async {
    await _coleccionProductos
        .doc(producto.id)
        .update(producto.toMap());
  }
}