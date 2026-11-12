import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/caja/repositories/caja_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final cajaRepositoryProvider = Provider(
  (ref) => CajaRepository(ref.watch(firestoreProvider))
  );

final ventasPorFechaProvider = StreamProvider.family<
QuerySnapshot<Map<String, dynamic>>,(DateTime, DateTime)
>(
  (ref, fechas) {
    final repository = ref.watch(cajaRepositoryProvider);

    return repository.obtenerVentasPorFecha(
      fechas.$1,
      fechas.$2,
    );
  },
);