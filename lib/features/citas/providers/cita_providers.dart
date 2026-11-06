import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/citas/repositories/cita_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cita.dart';

final citaRepositoryProvider = Provider(
  (ref) => CitaRepository(ref.watch(firestoreProvider)),
);

final citasProvider = StreamProvider.autoDispose<List<Cita>>(
  (ref) => ref.watch(citaRepositoryProvider).obtenerCitas(),
);

final citasPorUsuarioProvider = StreamProvider.autoDispose
    .family<List<Cita>, String>((ref, id) {
      return ref.watch(citaRepositoryProvider).obtenerCitasPorUsuario(uid: id);
    });

final proximaCitaProvider = StreamProvider.family<Cita?, String>(
  (ref, id) => ref.watch(citaRepositoryProvider).obtenerProximaCita(uid: id),
);

final citasEnAtencion = StreamProvider.autoDispose<List<Cita>>(
  (ref) => ref.watch(citaRepositoryProvider).obtenerCitasCompletadas(),
);
