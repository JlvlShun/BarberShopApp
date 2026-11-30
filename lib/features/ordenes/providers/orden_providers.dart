import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/ordenes/repositories/orden_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/string_formatter.dart';
import '../models/orden.dart';

final ordenRepositoryProvider = Provider(
  (ref) => OrdenRepository(ref.watch(firestoreProvider)),
);
final ordenesPendientesProvider = StreamProvider.autoDispose<List<Orden>>(
  (ref) => ref.watch(ordenRepositoryProvider).obtenerOrdenesPendientes(),
);
final ordenProvider = StreamProvider.autoDispose.family<Orden?, String>(
  (ref, id) => ref.watch(ordenRepositoryProvider).obtenerOrden(id),
);

final ordenesPorDiaProvider = StreamProvider.autoDispose
    .family<List<Orden>, DateTime>((ref, dia) {
      final rango = obtenerInicioFin('Dia', dia);

      return ref
          .watch(ordenRepositoryProvider)
          .obtenerOrdenes(desde: rango['inicio'], hasta: rango['fin']);
    });

final ordenProximaProvider = StreamProvider.autoDispose<Orden?>(
  (ref) => ref.watch(ordenRepositoryProvider).obtenerOrdenesProxima(),
);
