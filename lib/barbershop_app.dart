import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/caja/screens/caja_screen.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/autenticacion/screens/login_screen.dart';

import 'package:barbershop_app/core/theme/app_theme.dart';
import 'package:barbershop_app/features/ordenes/screens/agenda_cajero_screen.dart';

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
            data: (usuario) {
              if (usuario == null || !usuario.estaActivo) {
                return const Scaffold(
                  body: Center(child: Text('Usuario inactivo')),
                );
              }
              if (usuario.puedeCobrar && !usuario.esAdmin) {
                return const AgendaCajeroScreen();
              }
              return const CajaScreen();
            },
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
          );
        },
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
