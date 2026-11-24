import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/repositories/transaccion_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transaccionRepositoryProvider = Provider(
  (ref) => TransaccionRepository(ref.watch(firestoreProvider)),
);

final transaccionPorCajaProvider = StreamProvider.autoDispose
    .family<List<Transaccion>, String>(
      (ref, idCaja) =>
          ref.watch(transaccionRepositoryProvider).observarPorCaja(idCaja),
    );

final transaccionPorUsuarioProvider = StreamProvider.autoDispose
    .family<List<Transaccion>, String>(
      (ref, idUsuario) => ref
          .watch(transaccionRepositoryProvider)
          .observarPorUsuario(idUsuario),
    );

final transaccionPorMesProvider = StreamProvider.autoDispose
    .family<List<Transaccion>, ({int anio, int mes})>(
      (ref, filtros) => ref
          .watch(transaccionRepositoryProvider)
          .observarPorMes(filtros.anio, filtros.mes),
    );

final transaccionesPorFechaProvider = StreamProvider.autoDispose
.family<List<Transaccion>, (DateTime, DateTime)>(
  (ref, fechas) {
    return ref
    .watch(transaccionRepositoryProvider)
    .observarPorRango(fechas.$1, fechas.$2);
  }
);