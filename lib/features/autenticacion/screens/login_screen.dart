import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';

import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  bool _ocultarContrasena = true;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    final correo = _correoController.text.trim();
    final contrasena = _contrasenaController.text;
    if (correo.isEmpty || contrasena.isEmpty) {
      setState(() => _error = 'Ingresa tu correo y contraseña.');
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .iniciarSesion(correo, contrasena);
      // No hace falta Navigator.push: barbershop_app.dart detecta la sesión solo
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.fondo,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.acento,
                                width: 1.2,
                              ),
                            ),
                            // MAS ADELANTE CAMBIAR POR EL LOGO DE LA EMPRESA (SVG O PNG) 
                            child: const Text(
                              'B',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textoPrincipal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Título "THE BOSS BARBERS"
                        const Text(
                          'THE BOSS BARBERS',
                          textAlign: TextAlign.center,
                          style: AppStyles.marca,
                        ),
                        //ESTO SE PODRIA ELIMINAR NO LO VEO NECESARIO
                        const SizedBox(height: 6),
                        const Text(
                          'Aplicación interna · solo trabajadores',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textoApagado,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Correo
                        const Text('Correo electrónico', style: AppStyles.etiqueta),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _correoController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textoPrincipal,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'barbero2@thebossbarbers.cl',
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Contraseña
                        const Text('Contraseña', style: AppStyles.etiqueta),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _contrasenaController,
                          obscureText: _ocultarContrasena,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.textoPrincipal,
                          ),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _ocultarContrasena = !_ocultarContrasena;
                                });
                              },
                              icon: Icon(
                                _ocultarContrasena
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.textoApagado,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Aviso de error 
                        if (_error != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: AppStyles.tarjetaError,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 18,
                                  color: AppColors.textoCancelada,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textoCancelada,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Botón Entrar
                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: _cargando ? null : _iniciarSesion,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.botonPrincipal,
                              foregroundColor: AppColors.textoBotonPrincipal,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _cargando
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: AppColors.textoBotonPrincipal,
                                    ),
                                  )
                                : const Text(
                                    'Entrar',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 14),

                         // Olvidaste contraseña
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const Placeholder(),
                                ),
                              );
                            },
                            child: const Text(
                              '¿Olvidaste tu contraseña?',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textoPrincipal,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Caja informativa con ícono de reloj a la izquierda
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.superficieApagada,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.bordeTarjeta),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 18,
                                color: AppColors.textoApagado,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'La sesión queda abierta en tu teléfono hasta que la cierres desde tu perfil.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    height: 1.45,
                                    color: AppColors.textoSecundario,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),
                        const SizedBox(height: 24),

                        // Pie de pantalla 
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: AppColors.textoTenue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'La contraseña la custodia el servicio de autenticación',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textoTenue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}