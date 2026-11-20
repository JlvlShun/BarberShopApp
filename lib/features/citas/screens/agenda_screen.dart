import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/citas/screens/nueva_cita_screen.dart';
import 'package:barbershop_app/features/citas/widgets/cita_actual_card.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AgendaScreen extends ConsumerWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).value;
    return Scaffold(
      appBar: CustomAppBar(text: 'AGENDA ${usuario?.nombre.toUpperCase()}'),
      body: const AgendaBodyWidget(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NuevaCitaScreen()),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: const CustomBottomNav(),
    );
  }
}

class AgendaBodyWidget extends ConsumerWidget {
  const AgendaBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final Usuario? usuario = usuarioAsync.value;
    if (usuario == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final citas = ref.watch(
      usuario.esAdmin ? citasProvider : citasPorUsuarioProvider(usuario.id),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          if (usuario.atiendeCitas) ...[const ProximaCitaCard()],
          const SizedBox(height: 24),
          Expanded(
            child: citas.when(
              data: (citas) {
                if (citas.isEmpty) {
                  return const Center(
                    child: Text(
                      'Sin citas',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: citas.length,
                  itemBuilder: (context, index) {
                    final cita = citas[index];
                    return ListTile(
                      leading: Text('${cita.fecha.hour}:${cita.fecha.minute}'),
                      subtitle: Text(cita.nombreBarbero),
                      title: Text(cita.nombreCliente),
                      trailing: Text(cita.estado.name.toUpperCase()),
                      onTap: () {},
                      onLongPress: () {},
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error al cargar las citas: $error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
