import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CerrarCitaScreen extends ConsumerWidget {
  const CerrarCitaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: CustomAppBar(text: 'CERRAR CITA'),
      body: const CerrarCitaBodyWidget(),
      bottomNavigationBar: const CustomBottomNav(),
    );
  }
}

class CerrarCitaBodyWidget extends ConsumerWidget {
  const CerrarCitaBodyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviciosAsync = ref.watch(serviciosActivosProvider);

    return serviciosAsync.when(
      loading: () => CircularProgressIndicator(),
      error: (error, stackTrace) => Center(
        child: Text(
          'No se han podido cargar los datos de servicios y productos: \n$error',
        ),
      ),
      data: (servicios) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecciona los servicios realizados',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: servicios.length,
                  itemBuilder: (context, index) {
                    return CheckboxListTile(
                      title: Text(servicios[index].nombre),
                      value: false,
                      onChanged: (bool? valor) {},
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
