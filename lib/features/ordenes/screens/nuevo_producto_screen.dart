import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:barbershop_app/features/ordenes/widgets/productos_seleccionados_card.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/core/theme/styles.dart';

class NuevoProductoScreen extends ConsumerStatefulWidget {
  const NuevoProductoScreen({super.key});

  @override
  ConsumerState<NuevoProductoScreen> createState() => _NuevoProductoScreen();
}

class _NuevoProductoScreen extends ConsumerState<NuevoProductoScreen> {
  final List<ItemProducto> productosSeleccionados = [];

  @override
  Widget build(BuildContext context) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final productosAsync = ref.watch(productosActivosProvider);

    return Scaffold(
      appBar: CustomAppBar(
        titulo: 'Venta directa',
        subtitulo: usuarioAsync.value?.nombre,
      ),

      body: Column(
        children: [
          Flexible(
            child: productosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (productos) {
                if (productos.isEmpty) {
                  return const Center(
                    child: Text('No hay productos disponiles'),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Card(
                    child: Padding(
                      padding: AppStyles.paddingTarjeta,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: productos.length,
                        itemBuilder: (context, index) {
                          final producto = productos[index];

                          return ListTile(
                            title: Text(producto.nombre),
                            subtitle: Text(formatearMonto(producto.precio)),
                            trailing: IconButton(
                              onPressed: () {
                                setState(() {
                                  productosSeleccionados.add(
                                    ItemProducto.fromCatalogo(producto),
                                  );
                                });
                              },
                              icon: const Icon(Icons.add),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (productosSeleccionados.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ProductosSeleccionadosCard(productos: productosSeleccionados),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await ref
                              .read(ordenRepositoryProvider)
                              .crearVentaDirecta(
                                productos: productosSeleccionados,
                              );

                          if (!context.mounted) return;

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Orden creada correctamente'),
                            ),
                          );
                        } catch (error) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error al crear la orden: $error'),
                            ),
                          );
                        }
                      },
                      child: const Text('Crear orden'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
