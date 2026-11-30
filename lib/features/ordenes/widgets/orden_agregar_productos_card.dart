import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';

class OrdenAgregarProductosCard extends ConsumerWidget {
  final List<ItemProducto> productosPendientes;
  final void Function(ItemProducto) onAgregarProducto;
  final VoidCallback onConfirmarProductos;

  const OrdenAgregarProductosCard({
    super.key,
    required this.productosPendientes,
    required this.onAgregarProducto,
    required this.onConfirmarProductos,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(productosActivosProvider);

    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Agregar productos', style: AppStyles.tituloSeccion),
            const SizedBox(height: 12),

            productosAsync.when(
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stack) =>
                  Text('Error al cargar productos: $error'),
              data: (productos) => Column(
                children: [
                  ...productos.map(
                    (producto) => ListTile(
                      title: Text(producto.nombre),
                      subtitle: Text(formatearMonto(producto.precio.toString())),
                      trailing: IconButton(
                        onPressed: () {
                          onAgregarProducto(
                            ItemProducto.fromCatalogo(producto),
                          );
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ),
                  ),
                  if (productosPendientes.isNotEmpty) ...[
                    const SizedBox(height: 12),

                    Text(
                      '${productosPendientes.length} productos seleccionados',
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onConfirmarProductos,
                        child: const Text('Agregar productos'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
