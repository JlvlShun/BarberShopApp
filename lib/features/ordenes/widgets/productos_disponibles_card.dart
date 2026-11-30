import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/catalogo/models/producto.dart';
import 'package:material_ui/material_ui.dart';

class ProductosDisponiblesCard extends StatelessWidget {
  final List<Producto> productos;
  final int Function(String productoId) obtenerCantidad;
  final ValueChanged<Producto> onAgregar;
  final ValueChanged<String> onQuitar;

  const ProductosDisponiblesCard({
    super.key,
    required this.productos,
    required this.obtenerCantidad,
    required this.onAgregar,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Productos disponibles',
              style: AppStyles.textoTarjeta.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: productos.isEmpty
                  ? const Center(child: Text('No hay productos disponibles'))
                  : ListView.builder(
                      itemCount: productos.length,
                      itemBuilder: (context, index) {
                        final producto = productos[index];
                        final cantidad = obtenerCantidad(producto.id);

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(producto.nombre),
                          subtitle: Text(formatearMonto(producto.precio.toString())),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: cantidad > 0
                                    ? () => onQuitar(producto.id)
                                    : null,
                                icon: const Icon(Icons.remove),
                              ),
                              Text('$cantidad', style: AppStyles.monto),
                              IconButton(
                                onPressed: () => onAgregar(producto),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
