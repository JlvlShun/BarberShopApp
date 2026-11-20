import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
//import caja brayan
import 'package:barbershop_app/features/caja/screens/caja_screen.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
//no uso este import: import 'package:barbershop_app/features/citas/screens/agenda_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/autenticacion/screens/login_screen.dart';
//theme de la app
import 'package:barbershop_app/core/theme/app_theme.dart';

class BarberShopApp extends ConsumerWidget {
  const BarberShopApp({super.key});

  /*
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    return MaterialApp(
      title: 'Aplicación',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: authState.when(
        data: (user) =>
            user == null ? const LoginScreen() : const CajaScreen(),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
  */

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    final usuarioState = ref.watch(usuarioActualProvider);
    return MaterialApp(
      title: 'Aplicación',
      theme: AppTheme.dark,

      home: authState.when(
        data: (authUser) {
          if (authUser == null) return const LoginScreen();

          return usuarioState.when(
            data: (usuario) => usuario?.estaActivo == true ? const CajaScreen()
            : const Scaffold(body: Center(child: Text('Usuario activo')),
            ),
            loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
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
