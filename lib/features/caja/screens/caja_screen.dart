import 'package:flutter/material.dart';
import 'package:barbershop_app/features/caja/functions/caja_fechas.dart';
import 'package:barbershop_app/features/caja/providers/caja_filtro_providers.dart';
// importamos firestore para conectarnos con la base de datos
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
//imports de app bar y navigator bar
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';

import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';

import 'package:barbershop_app/features/caja/widgets/caja_fecha_navegacion.dart';

import 'package:barbershop_app/features/caja/widgets/caja_admin_view.dart';
import 'package:barbershop_app/features/caja/widgets/caja_barbero_view.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';

import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';

class CajaScreen extends ConsumerWidget {
  const CajaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(cajaFiltroProvider);

    final usuarioAsync = ref.watch(usuarioActualProvider);

    final fechas = obtenerInicioFin(filtro.periodo, filtro.fechaSeleccionada);

    final transaccionesAsync = ref.watch(
      transaccionesPorFechaProvider((fechas['inicio']!, fechas['fin']!)),
    );

    final ordenesAsync = ref.watch(ordenesCajaProvider);

    return Scaffold(
      appBar: CustomAppBar(
        titulo: 'Caja',
        subtitulo: usuarioAsync.value == null
            ? 'Cargando usuario'
            : '${usuarioAsync.value!.nombre} - ${usuarioAsync.value!.rol.name}',
        acciones: [
          TextButton(
            onPressed: () {
              ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Dia');
            },
            child: Text(
              'Dia',
              style: TextStyle(
                color: filtro.periodo == 'Dia'
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              ref
                  .read(cajaFiltroProvider.notifier)
                  .cambiarTipoPeriodo('Semana');
            },
            child: Text(
              'Semana',
              style: TextStyle(
                color: filtro.periodo == 'Semana'
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Mes');
            },
            child: Text(
              'Mes',
              style: TextStyle(
                color: filtro.periodo == 'Mes'
                    ? Theme.of(context).colorScheme.secondary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: usuarioAsync.when(
        data: (usuario) {
          if (usuario == null) {
            return const SizedBox.shrink();
          }

          return CustomBottomNav(
            rol: usuario.rol,
            selectedIndex: 0,
            onDestinationSelected: (index) async {
              if (index == 2) {
                await ref.read(authRepositoryProvider).cerrarSesion();
              }
            },
          );
        },
        loading: () => const SizedBox.shrink(),
        error: (error, stack) => const SizedBox.shrink(),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CajaFechaNavegacion(
              textoPeriodo: obtenerTextoPeriodo(
                filtro.periodo,
                filtro.fechaSeleccionada,
              ),
              onAnterior: () {
                ref.read(cajaFiltroProvider.notifier).moverFecha(-1);
              },
              onSiguiente: () {
                ref.read(cajaFiltroProvider.notifier).moverFecha(1);
              },
            ),

            const SizedBox(height: 20),

            usuarioAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (error, stack) => Text('Error usuario: $error'),

              data: (usuario) {
                if (usuario == null) {
                  return const Text('Usuario no encontrado');
                }

                if (usuario.rol != Rol.admin && usuario.rol != Rol.barbero) {
                  return const Text('No tienes acceso a caja');
                }

                return transaccionesAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => Text('Error transacciones: $error'),

                  data: (transacciones) {
                    return ordenesAsync.when(
                      loading: () => const CircularProgressIndicator(),
                      error: (error, stack) => Text('Error ordenes: $error'),

                      data: (ordenes) {
                        if (usuario.rol == Rol.admin) {
                          return CajaAdminView(
                            transacciones: transacciones,
                            ordenes: ordenes,
                          );
                        }

                        return CajaBarberoView(
                          usuario: usuario,
                          transacciones: transacciones,
                          ordenes: ordenes,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
