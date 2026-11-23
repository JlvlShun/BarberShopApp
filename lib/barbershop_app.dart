import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/caja/widgets/caja_tabla_barberos.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/usuarios/screens/mas_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/citas/screen/agenda_screen.dart';
import 'package:barbershop_app/features/ordenes/screens/agenda_cajero_screen.dart';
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
          data: (usuario) {
            // Sin documento en Firestore o usuario desactivado
            if (usuario == null || !usuario.estaActivo) {
              return const Scaffold(
                body: Center(child: Text('Usuario inactivo')),
              );
            }
            return _pantallaSegunRol(usuario);
          },
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (e, st) {
            debugPrint('Error usuario: $e\n$st');
            return Scaffold(body: Center(child: Text('Error: $e')));
          },
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    ),
  );
}

Widget _pantallaSegunRol(Usuario usuario) {
  if (usuario.esAdmin) return const MasScreen(); //Pagina de inicio de Admin
  if (usuario.atiendeCitas) return const  MasScreen(); //Pagina de inicio de Barbero
  if (usuario.puedeCobrar) return const MasScreen();//Pagina de inicio de Cajero

  return const Scaffold(
    body: Center(child: Text('USUARIO SIN ROL')),
  );
}
}
