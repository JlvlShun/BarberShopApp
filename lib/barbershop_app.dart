import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/citas/screen/agenda_screen.dart';
import 'package:barbershop_app/features/ordenes/screens/agenda_cajero_screen.dart';

import 'features/autenticacion/screens/login_screen.dart';

import 'package:barbershop_app/core/theme/app_theme.dart';

class BarberShopApp extends ConsumerWidget {
  const BarberShopApp({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authStateProvider, (previous, next) {
      final cargo = next is AsyncData;
      if (cargo && next.value == null && previous?.value != null) {
        _navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthGate()),
          (route) => false,
        );
      }
    });

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Aplicación',
      theme: AppTheme.darkTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final usuarioState = ref.watch(usuarioActualProvider);

    return authState.when(
      data: (authUser) {
        if (authUser == null) return const LoginScreen();

        return usuarioState.when(
          data: (usuario) {
            if (usuario == null || !usuario.estaActivo) {
              return Scaffold(
                body: Padding(
                  padding: AppStyles.paddingPantalla,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Actualmente tu cuenta está inactiva"),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () =>
                            ref.read(authRepositoryProvider).cerrarSesion(),
                        child: Text("Cerrar Sesión"),
                      ),
                    ],
                  ),
                ),
              );
            }
            return _pantallaSegunRol(usuario);
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, st) {
            debugPrint('Error usuario: $e\n$st');
            return Scaffold(body: Center(child: Text('Error: $e')));
          },
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Widget _pantallaSegunRol(Usuario usuario) {
    if (usuario.esAdmin) return const AgendaScreen();
    if (usuario.atiendeCitas) return const AgendaScreen();
    if (usuario.puedeCobrar) return const AgendaCajeroScreen();

    return const Scaffold(body: Center(child: Text('USUARIO SIN ROL')));
  }
}
