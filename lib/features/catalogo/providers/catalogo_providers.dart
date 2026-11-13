import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/catalogo/models/servicio.dart';
import 'package:barbershop_app/features/catalogo/repositories/catalogo_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/producto.dart';

final catalogoRepositoryProvider = Provider(
  (ref) => CatalogoRepository(ref.watch(firestoreProvider)),
);

final productosActivosProvider = StreamProvider.autoDispose<List<Producto>>(
  (ref) => ref.watch(catalogoRepositoryProvider).obtenerProductosActivos(),
);

final serviciosActivosProvider = StreamProvider.autoDispose<List<Servicio>>(
  (ref) => ref.watch(catalogoRepositoryProvider).obtenerServiciosActivos(),
);
