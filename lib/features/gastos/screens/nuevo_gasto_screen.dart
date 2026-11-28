import 'package:barbershop_app/features/transacciones/models/transaccion.dart';
import 'package:barbershop_app/features/transacciones/providers/transaccion_providers.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class NuevoGastoScreen extends ConsumerStatefulWidget {
  const NuevoGastoScreen({super.key});

  @override
  ConsumerState<NuevoGastoScreen> createState() => _NuevoGastoScreenState();
}

class _NuevoGastoScreenState extends ConsumerState<NuevoGastoScreen> {
  final conceptoController = TextEditingController();
  final montoController = TextEditingController();

  MetodoPago metodoPago = MetodoPago.efectivo;
  bool procesando = false;

  @override
  void dispose() {
    conceptoController.dispose();
    montoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Gasto')),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: conceptoController,
              decoration: const InputDecoration(
                labelText: 'Concepto',
                hintText: 'Pago de confort',
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: montoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto',
                prefixText: '\$',
              ),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<MetodoPago>(
              initialValue: metodoPago,
              decoration: const InputDecoration(labelText: 'Metodo de pago'),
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
                  setState(() => metodoPago = valor);
                }
              },
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: procesando
                    ? null
                    : () async {
                        final usuario = ref.read(usuarioActualProvider).value;
                        final concepto = conceptoController.text.trim();
                        final monto = int.tryParse(montoController.text.trim());

                        if (usuario == null ||
                            concepto.isEmpty ||
                            monto == null ||
                            monto <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Ingresa un concepto y monto valido',
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() => procesando = true);

                        try {
                          await ref
                              .read(transaccionRepositoryProvider)
                              .registrarEgreso(
                                idUsuario: usuario.id,
                                metodoPago: metodoPago,
                                monto: monto,
                                concepto: concepto,
                              );

                          if (!context.mounted) return;

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gasto registrado correctamente'),
                            ),
                          );
                        } catch (error) {

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Error al registrar el gasto: $error',
                              ),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => procesando = false);
                          }
                        }
                      },
                child: const Text('Registrar gasto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
