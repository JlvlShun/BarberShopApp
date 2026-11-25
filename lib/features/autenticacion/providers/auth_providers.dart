import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/autenticacion/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Expone la clase AuthRepository y sus métodos.
// Utiliza el provider de la instancia de FirebaseAuth para el constructor de AuthRepository.
final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(firebaseAuthProvider)),
);

// Expone el Stream de authStateChanges que proviene de AuthRepository.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

