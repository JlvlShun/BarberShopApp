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

final usuariosProvider = FutureProvider.autoDispose<List<Usuario>>(
  (ref) => ref.watch(usuarioRepositoryProvider).obtenerListaUsuarios(),
);

final adminsProvider = FutureProvider.autoDispose<List<Usuario>>(
  (ref) => ref.watch(usuarioRepositoryProvider).obtenerListaAdmins(),
);

final cajerosProvider = FutureProvider.autoDispose<List<Usuario>>(
  (ref) => ref.watch(usuarioRepositoryProvider).obtenerListaCajeros(),
);

final barberosProvider = FutureProvider.autoDispose<List<Usuario>>(
  (ref) => ref.watch(usuarioRepositoryProvider).obtenerListaBarberos(),
);
