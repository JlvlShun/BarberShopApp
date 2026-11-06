import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProximaCitaCard extends ConsumerWidget {
  const ProximaCitaCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(usuarioActualProvider).value;
    final proximaCita = ref.watch(proximaCitaProvider(usuario!.id));
    final Cita? citaActual = proximaCita.value;
    final repositorioCitas = ref.watch(citaRepositoryProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1F26),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          proximaCita.when(
            data: (cita) {
              if (cita == null) {
                return const Text(
                  'SIN CITAS PENDIENTES',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
              return Text(
                '${cita.fecha.hour}:${cita.fecha.minute} ${cita.nombreCliente}',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (error, stackTrace) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error al cargar cita: $error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white30,
                disabledForegroundColor: Colors.white60,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: citaActual == null
                  ? null
                  : () async {
                      if (context.mounted) {
                        final estado = await showDialog<EstadoCita>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Cerrar cita'),
                            content: Text(
                              '¿Se completó la cita con ${citaActual.nombreCliente}?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, EstadoCita.cancelada),
                                child: const Text(
                                  'No, marcar cancelada',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, EstadoCita.completada),
                                child: const Text(
                                  'Si, marcar completada',
                                  style: TextStyle(color: Colors.green),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (estado != null) {
                          repositorioCitas.actualizarEstadoCita(
                            citaActual.id,
                            estado,
                          );
                        }
                      }
                    },
              child: const Text(
                'Cerrar cita',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
