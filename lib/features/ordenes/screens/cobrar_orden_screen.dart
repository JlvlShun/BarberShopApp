import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/time_format.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';

class CobrarOrdenScreen extends ConsumerStatefulWidget {
  final Orden orden;

  const CobrarOrdenScreen({super.key, required this.orden});

  @override
  ConsumerState<CobrarOrdenScreen> createState() => _CobrarOrdenScreenState();
}

class _CobrarOrdenScreenState extends ConsumerState<CobrarOrdenScreen> {
  MetodoPago metodoPago = MetodoPago.efectivo;
  bool procesando = false;

  @override
  Widget build(BuildContext context) {
    final orden = widget.orden;
    final usuario = ref.watch(usuarioActualProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Cobrar orden')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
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

                    if (orden.productos.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: AppStyles.paddingTarjeta,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Productos', style: AppStyles.textoTarjeta),

                              const SizedBox(height: 8),

                              ...orden.productos.map(
                                (producto) => ListTile(
                                  title: Text(
                                    '${producto.nombre} x ${producto.cantidad}',
                                  ),
                                  trailing: Text(
                                    formatearMonto(producto.subtotal),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: AppStyles.paddingTarjeta,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Resumen del pago', style: AppStyles.tituloSeccion),

                    const SizedBox(height: 8),
                    
                    DropdownButtonFormField<MetodoPago>(
                      initialValue: metodoPago,
                      decoration: const InputDecoration(
                        labelText: 'Metodo de pago',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: MetodoPago.efectivo,
                          child: Text('Efectivo'),
                        ),
                        DropdownMenuItem(
                          value: MetodoPago.debito,
                          child: Text('Debito'),
                        ),
                        DropdownMenuItem(
                          value: MetodoPago.transferencia,
                          child: Text('Transferencia'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setState(() {
                            metodoPago = valor;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total a pagar'),
                        Text(
                          formatearMonto(orden.montoTotal),
                          style: AppStyles.monto,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: procesando || usuario == null
                                ? null
                                : () async {
                                    setState(() => procesando = true);

                                    try {
                                      await ref
                                          .read(transaccionRepositoryProvider)
                                          .registrarCobro(
                                            idOrden: orden.id,
                                            idUsuario: usuario.id,
                                            metodoPago: metodoPago,
                                          );

                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'orden cobrada correctamente',
                                              ),
                                            ),
                                          );

                                      Navigator.pop(context);
                                    } catch (error) {

                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Error al cobrar $error',
                                              ),
                                            ),
                                          );
                                    } finally {
                                      if (mounted) setState(() => procesando = false);
                                    }
                                  },

                            child: const Text('Cobrar'),
                          ),
                        ),
                        const SizedBox(width: 12),

                        Expanded(
                          child: OutlinedButton(
                            onPressed: procesando
                                ? null
                                : () async {
                                    final confirmar = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Anular orden'),
                                        content: const Text(
                                          'Seguro que deas anular esta orden?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancelar'),
                                          ),

                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text('Confirmar'),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirmar != true || !context.mounted) return;

                                    setState(() => procesando = true);

                                    try {
                                      await ref
                                          .read(ordenRepositoryProvider)
                                          .anularOrden(orden.id);

                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Orden anulada correctamente',
                                              ),
                                            ),
                                          );

                                      Navigator.pop(context);
                                    } catch (error) {
                                      if (!context.mounted) return;

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Error al anular: $error',
                                              ),
                                            ),
                                          );
                                    } finally {
                                      if (mounted) setState(() => procesando = false);
                                    }
                                  },
                            child: const Text('Anular'),
                          ),
                        ),
                      ],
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
