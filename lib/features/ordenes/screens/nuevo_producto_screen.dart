import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/features/catalogo/models/producto.dart';
import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/ordenes/widgets/productos_disponibles_card.dart';
import 'package:barbershop_app/features/ordenes/widgets/productos_seleccionados_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NuevoProductoScreen extends ConsumerStatefulWidget {
  const NuevoProductoScreen({super.key});

  @override
  ConsumerState<NuevoProductoScreen> createState() => _NuevoProductoScreen();
}

class _NuevoProductoScreen extends ConsumerState<NuevoProductoScreen> {
  final List<ItemProducto> productosSeleccionados = [];
  final TextEditingController _clienteController = TextEditingController();

  @override
  void dispose() {
    _clienteController.dispose();
    super.dispose();
  }

  int _cantidadDe(String productoId) {
    final index = productosSeleccionados.indexWhere(
      (item) => item.productoId == productoId,
    );
    return index == -1 ? 0 : productosSeleccionados[index].cantidad;
  }

  void _agregarUno(Producto producto) {
    setState(() {
      final index = productosSeleccionados.indexWhere(
        (item) => item.productoId == producto.id,
      );
      if (index != -1) {
        final actual = productosSeleccionados[index];
        productosSeleccionados[index] = ItemProducto(
          productoId: actual.productoId,
          nombre: actual.nombre,
          cantidad: actual.cantidad + 1,
          precioUnitario: actual.precioUnitario,
        );
      } else {
        productosSeleccionados.add(ItemProducto.fromCatalogo(producto));
      }
    });
  }

  void _quitarUno(String productoId) {
    final index = productosSeleccionados.indexWhere(
      (item) => item.productoId == productoId,
    );
    if (index == -1) return;

    setState(() {
      final actual = productosSeleccionados[index];
      if (actual.cantidad > 1) {
        productosSeleccionados[index] = ItemProducto(
          productoId: actual.productoId,
          nombre: actual.nombre,
          cantidad: actual.cantidad - 1,
          precioUnitario: actual.precioUnitario,
        );
      } else {
        productosSeleccionados.removeAt(index);
      }
    });
  }

  int get _totalOrden =>
      productosSeleccionados.fold<int>(0, (suma, item) => suma + item.subtotal);

  Future<void> _guardarOrden() async {
    final nombreCliente = _clienteController.text.trim();
    try {
      await ref
          .read(ordenRepositoryProvider)
          .crearVentaDirecta(
            productos: productosSeleccionados,
            nombreCliente: nombreCliente.isEmpty ? null : nombreCliente,
          );

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orden creada correctamente')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al crear la orden: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuarioAsync = ref.watch(usuarioActualProvider);
    final productosAsync = ref.watch(productosActivosProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBar(
        titulo: 'Venta directa',
        subtitulo: usuarioAsync.value?.nombre,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _clienteController,
              decoration: const InputDecoration(
                labelText: 'Nombre del cliente (opcional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 5,
              child: productosAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
                data: (productos) => ProductosDisponiblesCard(
                  productos: productos,
                  obtenerCantidad: _cantidadDe,
                  onAgregar: _agregarUno,
                  onQuitar: _quitarUno,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              flex: 4,
              child: ProductosSeleccionadosCard(
                productos: productosSeleccionados,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: AppStyles.textoTarjeta.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    formatearMonto(_totalOrden.toString()),
                    style: AppStyles.monto.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: productosSeleccionados.isEmpty
                    ? null
                    : _guardarOrden,
                child: const Text('Crear orden'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
