import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/cita_providers.dart';

class NuevaCitaScreen extends ConsumerStatefulWidget {
  const NuevaCitaScreen({super.key});

  @override
  ConsumerState<NuevaCitaScreen> createState() => _NuevaCitaScreenState();
}

class _NuevaCitaScreenState extends ConsumerState<NuevaCitaScreen> {
  late final TextEditingController ctrlNombreCliente;
  final DateTime fechaActual = DateTime.now();
  TimeOfDay? horaCita;

  @override
  void initState() {
    super.initState();
    ctrlNombreCliente = TextEditingController();
  }

  @override
  void dispose() {
    ctrlNombreCliente.dispose();
    super.dispose();
  }

  Future<void> seleccionarHora(BuildContext context) async {
    final TimeOfDay? horaSeleccionada = await showTimePicker(
      context: context,
      initialTime: horaCita ?? TimeOfDay.now(),
    );
    if (horaSeleccionada != null && horaSeleccionada != horaCita) {
      setState(() {
        horaCita = horaSeleccionada;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(usuarioActualProvider).value;
    final repository = ref.watch(citaRepositoryProvider);

    return Scaffold(
      appBar: CustomAppBar(),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          spacing: 10.0,
          children: [
            TextField(
              controller: ctrlNombreCliente,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                ),
                labelText: 'Nombre del cliente',
                floatingLabelBehavior: FloatingLabelBehavior.never,
              ),
            ),
            InkWell(
              onTap: () => seleccionarHora(context),
              borderRadius: BorderRadius.all(Radius.circular(10.0)),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10.0)),
                  border: Border.all(color: Colors.grey),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      horaCita != null
                          ? '${horaCita!.hour.toString().padLeft(2, '0')}:${horaCita!.minute.toString().padLeft(2, '0')}'
                          : 'Seleccionar hora',
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                if (horaCita == null) return;
                if (ctrlNombreCliente.text.isEmpty) return;
                final DateTime fecha = DateTime(
                  fechaActual.year,
                  fechaActual.month,
                  fechaActual.day,
                  horaCita!.hour,
                  horaCita!.minute,
                );
                final nuevaCita = Cita(
                  id: '',
                  idBarbero: usuario!.id,
                  nombreBarbero: usuario.nombre,
                  nombreCliente: ctrlNombreCliente.text.trim(),
                  fecha: fecha,
                  estado: EstadoCita.pendiente,
                );

                final citaIncidente = await repository.buscarCitaIncidente(
                  idBarbero: usuario.id,
                  fecha: fecha,
                );

                if (citaIncidente != null && context.mounted) {
                  final continuar = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      icon: Icon(Icons.warning_amber, color: Colors.amber),
                      alignment: Alignment.bottomCenter,
                      title: const Text('Horario Ocupado'),
                      content: Text(
                        'Ya tienes una cita con ${citaIncidente.nombreCliente} a esta hora. ¿Agendar de todas formas?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('No'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Si, agendar'),
                        ),
                      ],
                    ),
                  );
                  if (continuar != true) return;
                }
                await repository.crearNuevaCita(nuevaCita);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text('Guardar cita'),
            ),
          ],
        ),
      ),
    );
  }
}
