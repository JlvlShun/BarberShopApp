import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/screens/nuevo_producto_screen.dart';

class AgendaCajeroScreen extends ConsumerWidget {
  const AgendaCajeroScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).value;

    return Scaffold(
      appBar: CustomAppBar(titulo: 'Agenda Cajero'),

      bottomNavigationBar: usuario == null
          ? null
          : CustomBottomNav(
              usuario: usuario,
              selectedIndex: 0,
              onDestinationSelected: (index) async {
                if (index == 2) {
                  await ref.read(authRepositoryProvider).cerrarSesion();
                }
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NuevoProductoScreen())
          );
        },
        child: const Icon(Icons.add),
      ),
      body: const AgendaCajeroBodyWidget(),
    );
  }
}

class AgendaCajeroBodyWidget extends ConsumerWidget {
  const AgendaCajeroBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordenesAsync = ref.watch(ordenesPendientesProvider);

    return ordenesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (ordenes) {
        if (ordenes.isEmpty) {
          return const Center(child: Text('No hay ordenes pendientes'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: ordenes.length,
          itemBuilder: (context, index) {
            final orden = ordenes[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrdenCard(orden: orden)
            );
          },
        );
      },
    );
  }
}
