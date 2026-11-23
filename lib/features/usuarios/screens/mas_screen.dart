import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/usuarios/screens/perfil_admin_screen.dart';
import 'package:barbershop_app/features/usuarios/screens/perfil_screen.dart';
import 'package:barbershop_app/features/usuarios/widgets/card_mas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MasScreen extends ConsumerWidget {
  const MasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final usuarioRepo = ref.watch(usuarioRepositoryProvider);
    final cajaRepo = ref.watch(cajaRepositoryProvider);

    return Scaffold(
      appBar: CustomAppBar(
        titulo: 'Caja',
        subtitulo: usuarioAsync.value == null
            ? 'Cargando usuario'
            : '${usuarioAsync.value!.nombre} - ejemplo',
        acciones: [Placeholder()],
      ),
      bottomNavigationBar: usuarioAsync.when(
        data: (usuario) {
          if (usuario == null) return const SizedBox.shrink();
          return CustomBottomNav(
            rol: usuario.roles.first,
            selectedIndex: 0,
            onDestinationSelected: (index) async {
              if (index == 2) {
                await ref.read(authRepositoryProvider).cerrarSesion();
              }
            },
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
      ),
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
                CardMas(
                icono: Icons.person,
                titulo: 'Perfil',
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
                  accion: () => ref.read(authRepositoryProvider).cerrarSesion(),
                ),
              ],
            );
          }
          

          return ListView(
            padding: AppStyles.paddingPantalla,
            children: [
              SizedBox(height: 16),
              const Text('Gestión', style: AppStyles.subtitulo),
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
                        subtitulo: caja.totalEgresos.toString(),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 8),
              CardMas(
                icono: Icons.save_alt,
                titulo: "Exportar Documento del contador",
                accion: Placeholder.new, // ESPACIO PARA PONER FUNCION DE GENERACION DE DOCUMENTO PARA CONTADOR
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
                accion: () => ref.read(authRepositoryProvider).cerrarSesion(),
              ),
            ],
          );
        },
      ),
    );
  }
}
