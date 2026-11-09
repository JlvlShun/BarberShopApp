import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/producto.dart';
import '../repositories/producto_repository.dart';


final productoRepositoryProvider = Provider<ProductoRepository>((ref) {
  return ProductoRepository(FirebaseFirestore.instance);
});

final productosProvider = FutureProvider<List<Producto>>((ref) async {
  final repository = ref.watch(productoRepositoryProvider);

  return repository.obtenerProductos();
});