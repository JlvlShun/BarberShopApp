import 'package:barbershop_app/core/providers/firebase_providers.dart';
import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Ayuda al trabajador a solicitar un correo para elegir una contraseña nueva.
class RestablecerContrasenaScreen extends ConsumerStatefulWidget {
  const RestablecerContrasenaScreen({super.key});

  @override
  ConsumerState<RestablecerContrasenaScreen> createState() =>
      _RestablecerContrasenaScreenState();
}

class _RestablecerContrasenaScreenState
    extends ConsumerState<RestablecerContrasenaScreen> {
  final _correoController = TextEditingController();
  bool _enviando = false;
  String? _mensaje;
  bool _esError = false;

  @override
  void dispose() {
    _correoController.dispose();
    super.dispose();
  }

  Future<void> _enviarEnlace() async {
    final correo = _correoController.text.trim();
    if (correo.isEmpty) {
      setState(() {
        _esError = true;
        _mensaje = 'Ingresa tu correo electrónico.';
      });
      return;
    }

    setState(() {
      _enviando = true;
      _mensaje = null;
    });

    try {
      await ref
          .read(firebaseAuthProvider)
          .sendPasswordResetEmail(email: correo);
      if (mounted) {
        setState(() {
          _esError = false;
          _mensaje = 'Si existe una cuenta con ese correo, te llegará un enlace para cambiar tu contraseña.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _esError = true;
          _mensaje = 'No se pudo enviar el enlace. Revisa el correo escrito.';
        });
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Restablecer contraseña')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppStyles.paddingPantalla,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Escribe el correo con el que entras. Te llegará un enlace para elegir una contraseña nueva.',
                style: AppStyles.cuerpo,
              ),
              const SizedBox(height: 24),

              const Text('Correo electrónico', style: AppStyles.etiqueta),
              const SizedBox(height: 8),
              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'usuario@thebossbarbers.cl',
                ),
              ),
              const SizedBox(height: 16),

              if (_mensaje != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: _esError
                      ? AppStyles.tarjetaError
                      : AppStyles.tarjeta,
                  child: Text(
                    _mensaje!,
                    style: TextStyle(
                      fontSize: 13,
                      color: _esError
                          ? AppColors.textoCancelada
                          : AppColors.textoCompletada,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              ElevatedButton(
                onPressed: _enviando ? null : _enviarEnlace,
                child: Text(_enviando ? 'Enviando...' : 'Enviar enlace'),
              ),
              const SizedBox(height: 20),

              Container(
                padding: AppStyles.paddingTarjeta,
                decoration: AppStyles.tarjeta,
                child: const Text(
                  '¿Ya no entras a ese correo? Pídele al Administrador que te devuelva el acceso desde la ficha de trabajadores.',
                  style: AppStyles.detalle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
