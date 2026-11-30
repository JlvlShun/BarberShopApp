import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class OrdenDetalleCard extends ConsumerWidget {
  final Orden orden;

  const OrdenDetalleCard({super.key, required this.orden});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviciosTexto = orden.servicios.isEmpty
        ? 'Ninguno'
        : orden.servicios
              .map((s) => '${s.nombre} (${formatearMonto(s.precioAplicado.toString())})')
              .join(', ');

    final productosTexto = orden.productos.isEmpty
        ? 'Ninguno'
        : orden.productos
              .map(
                (p) =>
                    '${p.cantidad}x ${p.nombre} (${formatearMonto(p.subtotal.toString())})',
              )
              .join(', ');

    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: AppStyles.paddingTarjeta,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Datos de orden', style: AppStyles.tituloSeccion),
              const SizedBox(height: 8),
              Text(
                'Cliente: ${orden.nombreCliente ?? 'Sin nombre'}',
                style: AppStyles.textoTarjeta,
              ),
              if (orden.barberoId != null) ...[
                const SizedBox(height: 4),
                ref
                    .watch(nombreUsuarioProvider(orden.barberoId!))
                    .when(
                      loading: () => Text(
                        'Barbero: Cargando...',
                        style: AppStyles.textoTarjeta,
                      ),
                      error: (_, _) => Text(
                        'Barbero: No encontrado',
                        style: AppStyles.textoTarjeta,
                      ),
                      data: (nombre) => Text(
                        'Barbero: ${nombre ?? 'Sin nombre'}',
                        style: AppStyles.textoTarjeta,
                      ),
                    ),
              ],
              const SizedBox(height: 4),
              Text('Servicios: $serviciosTexto', style: AppStyles.textoTarjeta),
              const SizedBox(height: 4),
              Text('Productos: $productosTexto', style: AppStyles.textoTarjeta),
            ],
          ),
        ),
      ),
    );
  }
}
