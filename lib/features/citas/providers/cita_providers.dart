import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/citas/repositories/cita_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/string_formatter.dart';
import '../models/cita.dart';

final citaRepositoryProvider = Provider(
  (ref) => CitaRepository(ref.watch(firestoreProvider)),
);

final citasProvider = StreamProvider.autoDispose<List<Cita>>(
  (ref) => ref.watch(citaRepositoryProvider).obtenerCitas(),
);

final citasPorRango = StreamProvider.autoDispose
    .family<List<Cita>, ({DateTime? desde, DateTime? hasta})?>(
      (ref, rango) => ref
          .watch(citaRepositoryProvider)
          .obtenerCitas(desde: rango?.desde, hasta: rango?.hasta),
    );

final citasPorUsuarioProvider = StreamProvider.autoDispose
    .family<List<Cita>, String>((ref, id) {
      return ref.watch(citaRepositoryProvider).obtenerCitasPorUsuario(uid: id);
    });

final citasUsuarioDiaProvider = StreamProvider.autoDispose
    .family<List<Cita>, ({String id, DateTime dia})>((ref, filtros) {
      final rango = obtenerInicioFin('Dia', filtros.dia);

      return ref
          .watch(citaRepositoryProvider)
          .obtenerCitasPorUsuario(
            uid: filtros.id,
            desde: rango['inicio'],
            hasta: rango['fin'],
          );
    });

final proximaCitaProvider = StreamProvider.family<Cita?, String>(
  (ref, id) => ref.watch(citaRepositoryProvider).obtenerProximaCita(uid: id),
);
