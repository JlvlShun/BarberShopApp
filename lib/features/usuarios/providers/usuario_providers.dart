import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/usuarios/repositories/usuario_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/usuario.dart';

final usuarioRepositoryProvider = Provider(
  (ref) => UsuarioRepository(ref.watch(firestoreProvider)),
);

final usuarioActualProvider = StreamProvider<Usuario?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(usuarioRepositoryProvider).obtenerUsuarioActual(uid);
});

final barberosActivosProvider = FutureProvider<List<Usuario>>((ref) async {
  final todos = await ref
      .watch(usuarioRepositoryProvider)
      .obtenerListaUsuarios();
  return todos
      .where(
        (u) =>
            u.estaActivo &&
            (u.roles.contains(Rol.barbero) || u.roles.contains(Rol.barbero)),
      )
      .toList();
});

final nombreUsuarioProvider = FutureProvider.family<String?, String>((
  ref,
  uid,
) {
  return ref.watch(usuarioRepositoryProvider).obtenerNombreUsuarioPorId(uid);
});

final barberosProvider = FutureProvider<List<Usuario>>((ref) {
  return ref
      .watch(usuarioRepositoryProvider)
      .obtenerUsuariosPorRol(Rol.barbero);
});

final usuarioPorIdProvider = StreamProvider.family<Usuario?, String>((
  ref,
  uid,
) {
  return ref.watch(usuarioRepositoryProvider).obtenerUsuarioActual(uid);
});
