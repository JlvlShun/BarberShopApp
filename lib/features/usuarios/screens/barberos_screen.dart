import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BarberosScreen extends ConsumerWidget {
  const BarberosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listaBarberos = ref.watch(barberosProvider);
    return Scaffold(
      body: listaBarberos.when(
        data: (barberos) {
          if (barberos.isEmpty) {
            return const Center(child: Text('No hay'));
          }
          return ListView.builder(
            itemCount: barberos.length,
            itemBuilder: (context, index) {
              final barbero = barberos[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(barbero.nombre),
                subtitle: Text(barbero.correo),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => {},
              );
            },
          );
        },

        error: (objetoError, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Ocurrio un error: $objetoError',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
        ),

        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
