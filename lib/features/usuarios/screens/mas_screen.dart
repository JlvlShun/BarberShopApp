import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:barbershop_app/features/gastos/screens/gastos_screen.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/usuarios/screens/cajas_para_doc.dart';
import 'package:barbershop_app/features/usuarios/screens/perfil_admin_screen.dart';
import 'package:barbershop_app/features/usuarios/screens/perfil_screen.dart';
import 'package:barbershop_app/features/usuarios/widgets/card_mas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/string_formatter.dart';

class MasScreen extends ConsumerStatefulWidget {
  const MasScreen({super.key});

  @override
  ConsumerState<MasScreen> createState() => _MasScreenState();
}

class _MasScreenState extends ConsumerState<MasScreen> {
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
          content: Text(
            'Te enviamos un enlace de verificación al nuevo correo',
          ),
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
      await ref
          .read(authRepositoryProvider)
          .cambiarContrasenia(nuevaContrasena);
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
    final usuarioEnSesion = ref.watch(usuarioActualProvider).value;
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final usuarioRepo = ref.watch(usuarioRepositoryProvider);
    final cajaRepo = ref.watch(cajaRepositoryProvider);

    return Scaffold(
      bottomNavigationBar: usuarioEnSesion == null
          ? null
          : CustomBottomNav(usuario: usuarioEnSesion),
      body: usuarioAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (usuario) {
          if (usuario == null) {
            return const Center(child: Text('El usuario no existe'));
          }
          if (!usuario.esAdmin) {
            return ListView(
              padding: AppStyles.paddingPantalla,
              children: [
                const Text('Gestión', style: AppStyles.subtitulo),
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
                            text: usuario.roles.map((r) => r.name).join(', '),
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
                    const SizedBox(height: 16),
                    TextField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Nuevo correo',
                      ),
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
                      decoration: const InputDecoration(
                        labelText: 'Nueva contraseña',
                      ),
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
            );
          }

          return ListView(
            padding: AppStyles.paddingPantalla,
            children: [
              SizedBox(height: 16),
              SizedBox(height: 8),
              FutureBuilder<Caja>(
                future: cajaRepo.obtenerCajaActual(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  final caja = snapshot.data;

                  if (caja == null) {
                    return CardMas(
                      icono: Icons.receipt,
                      titulo: "Gastos del Mes",
                      subtitulo: "No hay caja actualmente",
                    );
                  }

                  return Column(
                    children: [
                      CardMas(
                        icono: Icons.receipt,
                        titulo: "Gastos del Mes",
                        subtitulo: formatearMonto(caja.totalEgresos.toString()),
                        accion: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const GastosScreen(),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 8),
              CardMas(
                icono: Icons.save_alt,
                titulo: "Exportar Documento del contador",
                accion: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => CajasDocScreen()));
                },
              ),
              SizedBox(height: 8),
              const Text('Trabajadores', style: AppStyles.subtitulo),
              const SizedBox(height: 8),
              FutureBuilder<List<Usuario>>(
                future: usuarioRepo.obtenerListaUsuarios(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  }
                  final usuarios = snapshot.data ?? [];
                  if (usuarios.isEmpty) return const Text('No hay usuarios');

                  return Column(
                    children: [
                      for (final u in usuarios)
                        if (u.id != usuario.id)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: CardMas(
                              titulo: u.nombre,
                              subtitulo: u.roles
                                  .map((r) => r.name)
                                  .join(', ')
                                  .toUpperCase(),
                              icono: Icons.people_outline,
                              accion: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PerfilAdminScreen(usuario: u),
                                  ),
                                );
                              },
                            ),
                          ),
                    ],
                  );
                },
              ),
              const Text('Gestión', style: AppStyles.subtitulo),
              const SizedBox(height: 16),
              CardMas(
                icono: Icons.person,
                titulo: 'Perfil',
                subtitulo: usuario.nombre.toUpperCase(),
                accion: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PerfilScreen(usuario: usuario),
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),
              CardMas(
                icono: Icons.logout,
                titulo: 'Cerrar sesión',
                peligro: true,
                accion: () async {
                  await ref.read(authRepositoryProvider).cerrarSesion();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
