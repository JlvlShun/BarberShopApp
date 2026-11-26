import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:material_ui/material_ui.dart';

class OrdenDetalleCard extends StatelessWidget {
  final Orden orden;
  final List<ItemProducto> productos;

  const OrdenDetalleCard({
    super.key,
    required this.orden,
    required this.productos,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppStyles.paddingTarjeta,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              orden.nombreCliente ?? 'Venta directa',
              style: AppStyles.tituloSeccion,
            ),

            const SizedBox(height: 16),

            if (orden.servicios.isNotEmpty)
              Card(
                child: Padding(
                  padding: AppStyles.paddingTarjeta,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Servicios realizados',
                        style: AppStyles.textoTarjeta,
                      ),

                      const SizedBox(height: 8),

                      ...orden.servicios.map(
                        (servicio) => ListTile(
                          title: Text(servicio.nombre),
                          trailing: Text(
                            formatearMonto(servicio.precioAplicado),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 12),

            if (productos.isNotEmpty)
              Card(
                child: Padding(
                  padding: AppStyles.paddingTarjeta,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Productos', style: AppStyles.textoTarjeta),

                      const SizedBox(height: 8),

                      ...productos.map(
                        (producto) => ListTile(
                          title: Text(
                            '${producto.nombre} x ${producto.cantidad}',
                          ),
                          trailing: Text(formatearMonto(producto.subtotal)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
