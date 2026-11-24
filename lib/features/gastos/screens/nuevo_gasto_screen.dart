import 'package:material_ui/material_ui.dart';

class NuevoGastoScreen extends StatefulWidget {
  const NuevoGastoScreen({super.key});

  @override
  State<NuevoGastoScreen> createState() => _NuevoGastoScreenState();
}

class _NuevoGastoScreenState extends State<NuevoGastoScreen> {
  final conceptoController = TextEditingController();
  final montoController = TextEditingController();

  String metodoPago = 'Efectivo';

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

            DropdownButtonFormField<String>(
              initialValue: metodoPago,
              decoration: const InputDecoration(labelText: 'Metodo de pago'),
              items: ['Efectivo', 'Debito', 'Transferencia']
                  .map(
                    (metodo) =>
                        DropdownMenuItem(value: metodo, child: Text(metodo)),
                  )
                  .toList(),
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
                onPressed: () {},
                child: const Text('Registrar gasto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
