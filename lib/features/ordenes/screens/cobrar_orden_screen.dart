import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_agregar_productos_card.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_detalle_card.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_resumen_pago_card.dart';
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

  final List<ItemProducto> productosPendientes = [];
  final List<ItemProducto> productosAgregados = [];

  Future<void> cobrarOrden() async {
    if (procesando || productosPendientes.isNotEmpty) return;

    final usuario = ref.read(usuarioActualProvider).value;
    if (usuario == null) return;

    setState(() => procesando = true);

    try {
      await ref
          .read(transaccionRepositoryProvider)
          .registrarCobro(
            idOrden: widget.orden.id,
            idUsuario: usuario.id,
            metodoPago: metodoPago,
            productosAgregados: productosAgregados,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Orden cobrada con exito')));

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al cobrar: $error')));
    } finally {
      if (mounted) {
        setState(() => procesando = false);
      }
    }
  }

  Future<void> anularOrden() async {
    if (procesando) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Anular orden'),
        content: const Text('Estas seguro que deas anular esta orden?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;

    setState(() => procesando = true);

    try {
      await ref.read(ordenRepositoryProvider).anularOrden(widget.orden.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Orden anulada correctamente')));

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al anular: $error')));
    } finally {
      if (mounted) {
        setState(() => procesando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orden = widget.orden;
    final usuario = ref.watch(usuarioActualProvider).value;

    final totalAgregado = productosAgregados.fold<int>(
      0,
      (total, producto) => total + producto.subtotal,
    );

    final totalActualizado = orden.montoTotal + totalAgregado;

    final hayProductosPendientes = productosPendientes.isNotEmpty;

    final productosFinales = [...orden.productos, ...productosAgregados];

    return Scaffold(
      appBar: AppBar(title: const Text('Cobrar orden')),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            OrdenDetalleCard(orden: orden, productos: productosFinales),

            const SizedBox(height: 20),

            OrdenAgregarProductosCard(
              productosPendientes: productosPendientes,
              onAgregarProducto: (producto) {
                setState(() {
                  productosPendientes.add(producto);
                });
              },
              onConfirmarProductos: () {
                setState(() {
                  productosAgregados.addAll(productosPendientes);
                  productosPendientes.clear();
                });
              },
            ),

            const SizedBox(height: 20),

            OrdenResumenPagoCard(
              total: totalActualizado,
              metodoPago: metodoPago,
              procesando: procesando,
              puedeCobrar: usuario != null && !hayProductosPendientes,
              onCambiarMetodo: (valor) {
                setState(() {
                  metodoPago = valor;
                });
              },
              onCobrar: cobrarOrden,
              onAnular: anularOrden,
            ),
          ],
        ),
      ),
    );
  }
}
