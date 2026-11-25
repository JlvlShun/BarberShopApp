import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/usuarios/widgets/card_mas.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/core/theme/colors.dart';

class PerfilScreen extends ConsumerStatefulWidget {
  final Usuario usuario;

  const PerfilScreen({super.key, required this.usuario});

  @override
  ConsumerState<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends ConsumerState<PerfilScreen> {
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _cambiarCorreo() async {
    final mensajes = ScaffoldMessenger.of(context);
    final nuevoCorreo = _correoController.text.trim();

    if (nuevoCorreo.isEmpty) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('Escribe el nuevo correo')),
      );
      return;
    }

    try {
      await ref.read(authRepositoryProvider).cambiarCorreo(nuevoCorreo);
      _correoController.clear();
      mensajes.showSnackBar(
        const SnackBar(
          content: Text('Te enviamos un enlace de verificación al nuevo correo'),
        ),
      );
    } catch (e) {
      mensajes.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _cambiarContrasena() async {
    final mensajes = ScaffoldMessenger.of(context);
    final nuevaContrasena = _contrasenaController.text;

    if (nuevaContrasena.isEmpty) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('Escribe la nueva contraseña')),
      );
      return;
    }

    try {
      await ref.read(authRepositoryProvider).cambiarContrasenia(nuevaContrasena);
      _contrasenaController.clear();
      mensajes.showSnackBar(
        const SnackBar(content: Text('Contraseña actualizada')),
      );
    } catch (e) {
      mensajes.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuario;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: AppStyles.paddingPantalla,
        children: [
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(usuario.nombre, style: AppStyles.tituloPantalla),
              const SizedBox(height: 4),
              Text(usuario.correo, style: AppStyles.subtitulo),
              const SizedBox(height: 16),
              Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'ROLES:   '),
                  TextSpan(
                    text: '${usuario.roles.map((r) => r.name).join(', ')}',
                    style: AppStyles.monto.copyWith(
                      color: AppColors.acentoClaro,
                    ),
                  ),
                ],
              ),
            ),
            

            Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'ESTADO:   '),
                  TextSpan(
                    text: usuario.estaActivo ? 'Activo' : 'Inactivo',
                    style: AppStyles.textoTarjeta.copyWith(
                      color: usuario.estaActivo
                          ? AppColors.textoCompletada
                          : AppColors.textoCancelada,
                    ),
                  ),
                ],
              ),
            ),

            Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'COMISIÓN ACTUAL:   '),
                  TextSpan(
                    text: '${usuario.porcentajeComision}%',
                    style: AppStyles.monto.copyWith(
                      color: AppColors.acentoClaro,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

              TextField(
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Nuevo correo'),
              ),
              const SizedBox(height: 8),
              CardMas(
                icono: Icons.mail,
                titulo: 'Editar Correo',
                peligro: false,
                accion: _cambiarCorreo,
              ),
              const SizedBox(height: 24),

              TextField(
                controller: _contrasenaController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Nueva contraseña'),
              ),
              const SizedBox(height: 8),
              CardMas(
                icono: Icons.lock,
                titulo: 'Restablecer Contraseña',
                peligro: false,
                accion: _cambiarContrasena,
              ),
            ],
          ),

          const SizedBox(height: 24),
          CardMas(
            icono: Icons.logout,
            titulo: 'Cerrar sesión',
            peligro: true,
            accion: () => ref.read(authRepositoryProvider).cerrarSesion(),
          ),
        ],
      ),
    );
  }
}