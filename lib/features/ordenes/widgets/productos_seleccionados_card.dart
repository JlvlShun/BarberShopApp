import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:material_ui/material_ui.dart';

class ProductosSeleccionadosCard extends StatelessWidget {
  final List<ItemProducto> productos;

  const ProductosSeleccionadosCard({super.key, required this.productos});

  @override
  Widget build(BuildContext context) {
    final total = productos.fold<int>(
      0,
      (suma, producto) => suma + producto.subtotal,
    );

    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Productos seleccionados', style: AppStyles.tituloSeccion),
            const SizedBox(height: 12),

            ...productos.map(
              (producto) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${producto.nombre} x ${producto.cantidad}',
                        style: AppStyles.cuerpo,
                      ),
                    ),
                    Text(
                      formatearMonto(producto.subtotal),
                      style: AppStyles.monto,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppStyles.textoTarjeta),
                Text(formatearMonto(total), style: AppStyles.monto),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
