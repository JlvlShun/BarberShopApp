import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/caja/repositories/caja_respository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cajaRepositoryProvider = Provider(
  (ref) => CajaRepository(ref.watch(firestoreProvider)),
);

final cajaProvider = StreamProvider.autoDispose.family<Caja?, String>(
  (ref, idCaja) => ref.watch(cajaRepositoryProvider).observarCaja(idCaja),
);
