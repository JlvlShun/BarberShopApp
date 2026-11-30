import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:material_ui/material_ui.dart';

class ProductosSeleccionadosCard extends StatelessWidget {
  final List<ItemProducto> productos;

  const ProductosSeleccionadosCard({super.key, required this.productos});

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
              'Productos seleccionados',
              style: AppStyles.textoTarjeta.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Producto',
                    style: AppStyles.detalle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Cantidad',
                    textAlign: TextAlign.center,
                    style: AppStyles.detalle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Precio',
                    textAlign: TextAlign.end,
                    style: AppStyles.detalle.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 12),
            Expanded(
              child: productos.isEmpty
                  ? const Center(child: Text('Sin productos agregados'))
                  : ListView.separated(
                      itemCount: productos.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = productos[index];

                        return Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                item.nombre,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${item.cantidad}',
                                textAlign: TextAlign.center,
                                style: AppStyles.monto,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                formatearMonto(item.subtotal.toString()),
                                textAlign: TextAlign.end,
                                style: AppStyles.monto,
                              ),
                            ),
                          ],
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
