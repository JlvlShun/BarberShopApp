import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/caja/repositories/caja_repository.dart';
import 'package:barbershop_app/features/transacciones/repositories/transaccion_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';


final cajaRepositoryProvider = Provider(
  (ref) => CajaRepository(ref.watch(firestoreProvider))
  );

final transaccionRepositoryProvider = Provider(
  (ref) => TransaccionRepository(ref.watch(firestoreProvider))
);

final transaccionesPorFechaProvider = 
StreamProvider.family<List<Transaccion>,(DateTime, DateTime)
>(
  (ref, fechas) {
    final repository = ref.watch(transaccionRepositoryProvider);

    return repository.observarPorRango(
      fechas.$1,
      fechas.$2,
    );
  },
);