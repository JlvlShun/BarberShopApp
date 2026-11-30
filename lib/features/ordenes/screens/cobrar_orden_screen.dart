import 'package:barbershop_app/features/catalogo/models/producto.dart';
import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_detalle_card.dart';
import 'package:barbershop_app/features/ordenes/widgets/orden_resumen_pago_card.dart';
import 'package:barbershop_app/features/ordenes/widgets/productos_disponibles_card.dart';
import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CobrarOrdenScreen extends ConsumerStatefulWidget {
  final Orden orden;

  const CobrarOrdenScreen({super.key, required this.orden});

  @override
  ConsumerState<CobrarOrdenScreen> createState() => _CobrarOrdenScreenState();
}

class _CobrarOrdenScreenState extends ConsumerState<CobrarOrdenScreen> {
  MetodoPago metodoPago = MetodoPago.efectivo;
  bool procesando = false;
  final List<ItemProducto> productosAgregados = [];

  int _cantidadAgregadaDe(String productoId) {
    final index = productosAgregados.indexWhere(
      (item) => item.productoId == productoId,
    );
    return index == -1 ? 0 : productosAgregados[index].cantidad;
  }

  void _agregarUno(Producto producto) {
    setState(() {
      final index = productosAgregados.indexWhere(
        (item) => item.productoId == producto.id,
      );
      if (index != -1) {
        final actual = productosAgregados[index];
        productosAgregados[index] = ItemProducto(
          productoId: actual.productoId,
          nombre: actual.nombre,
          cantidad: actual.cantidad + 1,
          precioUnitario: actual.precioUnitario,
        );
      } else {
        productosAgregados.add(ItemProducto.fromCatalogo(producto));
      }
    });
  }

  void _quitarUno(String productoId) {
    final index = productosAgregados.indexWhere(
      (item) => item.productoId == productoId,
    );
    if (index == -1) return;

    setState(() {
      final actual = productosAgregados[index];
      if (actual.cantidad > 1) {
        productosAgregados[index] = ItemProducto(
          productoId: actual.productoId,
          nombre: actual.nombre,
          cantidad: actual.cantidad - 1,
          precioUnitario: actual.precioUnitario,
        );
      } else {
        productosAgregados.removeAt(index);
      }
    });
  }

  Future<void> cobrarOrden() async {
    if (procesando) return;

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Orden cobrada con exito')));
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
        content: const Text('Estas seguro que deseas anular esta orden?'),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orden anulada correctamente')),
      );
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
    final productosAsync = ref.watch(productosActivosProvider);

    final totalAgregado = productosAgregados.fold<int>(
      0,
      (total, producto) => total + producto.subtotal,
    );

    final totalActualizado = orden.montoTotal + totalAgregado;

    return Scaffold(
      appBar: AppBar(title: const Text('Cobrar orden')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (orden.citaId != null) ...[
              OrdenDetalleCard(orden: orden),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: productosAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
                data: (productos) => ProductosDisponiblesCard(
                  productos: productos,
                  obtenerCantidad: _cantidadAgregadaDe,
                  onAgregar: _agregarUno,
                  onQuitar: _quitarUno,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OrdenResumenPagoCard(
              total: totalActualizado,
              metodoPago: metodoPago,
              procesando: procesando,
              puedeCobrar: usuario != null,
              onCambiarMetodo: (valor) {
                setState(() => metodoPago = valor);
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
