import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
//import caja brayan

import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/usuarios/screens/mas_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/autenticacion/screens/login_screen.dart';

//theme de la app
import 'package:barbershop_app/core/theme/app_theme.dart';

class BarberShopApp extends ConsumerWidget {
  const BarberShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    final usuarioState = ref.watch(usuarioActualProvider);
    return MaterialApp(
      title: 'Aplicación',
      theme: AppTheme.darkTheme,

      home: authState.when(
        data: (authUser) {
          if (authUser == null) return const LoginScreen();

          return usuarioState.when(
            data: (usuario) => usuario?.estaActivo == true
                ? const MasScreen()
                : const Scaffold(body: Center(child: Text('Usuario activo'))),
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (e, st) {
              debugPrint('Error usuario: $e\n$st');
              return Scaffold(body: Center(child: Text('Error: $e')));
            },
          );
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
