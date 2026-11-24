import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/caja/models/caja.dart';
import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:barbershop_app/features/usuarios/widgets/card_mas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CajasDocScreen extends ConsumerWidget {
  const CajasDocScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final cajaRepo = ref.watch(cajaRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Exportar Documento')),
      body: usuarioAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (usuario) {
          if (usuario == null) {
            return const Center(child: Text('El usuario no existe'));
          }

          return ListView(
            padding: AppStyles.paddingPantalla,
            children: [
              SizedBox(height: 16),
              const Text(
                'Escoje la fecha de la caja',
                style: AppStyles.tituloPantalla,
              ),

              SizedBox(height: 8),
              const SizedBox(height: 8),
              FutureBuilder<List<Caja>>(
                future: cajaRepo.listarCajas(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Error al cargar: ${snapshot.error}');
                  }
                  final cajas = snapshot.data ?? [];
                  if (cajas.isEmpty){
                    return const Text('Actualmente no hay ninguna caja');}

                  return Column(
                    children: [
                      for (final c in cajas)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: CardMas(
                            titulo: c.periodo,
                            subtitulo: 'clp ${c.totalGeneral.toString()} ',
                            icono: Icons.atm_rounded,
                            accion: () {
                              Placeholder(); //funcionDocContador(c)
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
