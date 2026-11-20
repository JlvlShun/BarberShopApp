import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/citas/screens/agenda_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/autenticacion/screens/login_screen.dart';

class BarberShopApp extends ConsumerWidget {
  const BarberShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'Aplicación',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: authState.when(
        data: (user) =>
            user == null ? const LoginScreen() : const AgendaScreen(),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
