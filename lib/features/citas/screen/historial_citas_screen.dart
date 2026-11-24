import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/citas/widgets/cita_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Presenta las citas que ya se completaron o se cancelaron.
class HistorialCitasScreen extends ConsumerWidget {
  const HistorialCitasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).asData?.value;
    final citasAsync = (usuario == null || usuario.esAdmin)
        ? ref.watch(citasProvider)
        : ref.watch(citasPorUsuarioProvider(usuario.id));

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de citas')),
      body: citasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (citas) {
          final historial =
              citas.where((c) => c.estado != EstadoCita.pendiente).toList()
                ..sort((a, b) => b.fecha.compareTo(a.fecha));

          if (historial.isEmpty) {
            return const Center(
              child: Text(
                'No hay citas completadas o canceladas.',
                style: AppStyles.subtitulo,
              ),
            );
          }

          return ListView.separated(
            padding: AppStyles.paddingPantalla,
            itemCount: historial.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => CitaCard(cita: historial[i]),
          );
        },
      ),
    );
  }
}
