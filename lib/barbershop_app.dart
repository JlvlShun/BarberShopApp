import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BarberShopApp extends ConsumerWidget {
  const BarberShopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    // REEMPLAZAR LA CONMUTACIÓN QUE HAGAN
    return MaterialApp(
      title: 'Aplicación',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: authState.when(
        data: (user) => user == null
            ? const Scaffold(
                body: Center(child: Text('COLOCAR LOGIN SCREEN ACA')),
              )
            : const Scaffold(
                body: Center(child: Text('COLOCAR HOMESCREEN DE USUARIO ACA')),
              ),
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
    );
  }
}
