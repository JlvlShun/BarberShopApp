import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final ctrlCorreo = TextEditingController();
  final ctrlContrasenia = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final autenticacion = ref.watch(authRepositoryProvider);
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          spacing: 20.0,
          children: [
            Container(
              width: 50.0,
              height: 50.0,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Center(
                child: const Text('B', style: TextStyle(fontSize: 24)),
              ),
            ),
            const Text('BARBERIA', style: TextStyle(fontSize: 24)),
            TextField(
              controller: ctrlCorreo,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                ),
                labelText: 'Correo',
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
            ),
            TextField(
              controller: ctrlContrasenia,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                ),
                labelText: 'Contraseña',
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
            ),
            ElevatedButton(
              onPressed: () => autenticacion.iniciarSesion(
                ctrlCorreo.text.trim(),
                ctrlContrasenia.text.trim(),
              ),
              child: const Text('Ingresar'),
            ),
          ],
        ),
      ),
    );
  }
}
