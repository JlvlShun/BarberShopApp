import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/usuarios/repositories/usuario_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/usuario.dart';

/* NOTAS:
    Providers para los metodos de UsuarioRepository.
    Los metodos que utilizan Stream se exponen con StreamProvider.
    Los que usan Future se exponen con FutureProvider.
    Los metodos que ejecutan una acción pero no devuelven datos como crearNuevoUsuario, cambiarEstadoUsuario y cambiarPorcentajeComisionUsuario se llaman a través de usuarioRepositoryProvider.
*/

final usuarioRepositoryProvider = Provider(
  (ref) => UsuarioRepository(ref.watch(firestoreProvider)),
);

final usuarioActualProvider = StreamProvider<Usuario?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(usuarioRepositoryProvider).obtenerUsuarioActual(uid);
});

// Obtiene solo los usuarios activos con rol barbero o admin (quienes atienden cortes).
final barberosActivosProvider = FutureProvider<List<Usuario>>((ref) async {
  final todos = await ref.watch(usuarioRepositoryProvider).obtenerListaUsuarios();
  return todos
      .where(
        (u) =>
            u.estaActivo &&
            (u.roles.contains(Rol.barbero) || u.roles.contains(Rol.admin)),
      )
      .toList();
});

final barberosProvider = FutureProvider<List<Usuario>>((ref) {
  return ref
      .watch(usuarioRepositoryProvider)
      .obtenerUsuariosPorRol(Rol.barbero);
});

final usuarioPorIdProvider = StreamProvider.family<Usuario?, String>((ref, uid) {
  return ref.watch(usuarioRepositoryProvider).obtenerUsuarioActual(uid);
});