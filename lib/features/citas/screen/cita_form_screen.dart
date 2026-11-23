import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Permite crear una cita o modificar una que todavía esté pendiente.
class CitaFormScreen extends ConsumerStatefulWidget {
  const CitaFormScreen({super.key, this.cita});

  final Cita? cita;

  @override
  ConsumerState<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends ConsumerState<CitaFormScreen> {
  final _clienteController = TextEditingController();
  DateTime _fecha = DateTime.now();
  TimeOfDay _hora = const TimeOfDay(hour: 12, minute: 0);
  String? _idBarbero;
  bool _guardando = false;

  bool get _esEdicion => widget.cita != null;

  @override
  void initState() {
    super.initState();
    // Al abrir una cita existente, mostramos los datos que ya tenía guardados.
    if (widget.cita != null) {
      _clienteController.text = widget.cita!.nombreCliente;
      _fecha = widget.cita!.fecha;
      _hora = TimeOfDay.fromDateTime(widget.cita!.fecha);
      _idBarbero = widget.cita!.idBarbero;
    }
  }

  @override
  void dispose() {
    _clienteController.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (elegida != null) {
      setState(() => _fecha = elegida);
    }
  }

  Future<void> _elegirHora() async {
    final elegida = await showTimePicker(
      context: context,
      initialTime: _hora,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (elegida != null) {
      setState(() => _hora = elegida);
    }
  }

  Future<bool> _preguntarSiGuardaConChoque(Cita choque) async {
    final h = choque.fecha.hour.toString().padLeft(2, '0');
    final m = choque.fecha.minute.toString().padLeft(2, '0');

    final respuesta = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Horario ocupado'),
        content: Text(
          '${choque.nombreBarbero} ya tiene cita a las $h:$m con ${choque.nombreCliente}. ¿Guardar igual?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cambiar hora'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar igual'),
          ),
        ],
      ),
    );
    return respuesta == true;
  }

  Usuario? _obtenerBarberoElegido(List<Usuario> barberos) {
    final usuarioActual = ref.read(usuarioActualProvider).asData?.value;

    // Un barbero crea o modifica la cita siempre a su propio nombre.
    if (usuarioActual != null && !usuarioActual.esAdmin) {
      return usuarioActual;
    }
    // Un administrador puede elegir qué barbero atenderá al cliente.
    for (final b in barberos) {
      if (b.id == _idBarbero) return b;
    }
    if (barberos.isNotEmpty) return barberos.first;
    return usuarioActual;
  }

  Future<void> _guardar(List<Usuario> barberos) async {
    final cliente = _clienteController.text.trim();
    final barbero = _obtenerBarberoElegido(barberos);

    if (cliente.isEmpty || barbero == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el nombre del cliente.')),
      );
      return;
    }

    final fechaHora = DateTime(
      _fecha.year,
      _fecha.month,
      _fecha.day,
      _hora.hour,
      _hora.minute,
    );

    setState(() => _guardando = true);
    try {
      final repo = ref.read(citaRepositoryProvider);

      if (_esEdicion) {
        await repo.actualizarDatosCita(
          widget.cita!.id,
          cliente,
          fechaHora,
          barbero,
        );
      } else {
        // Antes de guardar, revisamos si el barbero ya tiene una cita a esa hora.
        final choque = await repo.buscarCitaIncidente(
          idBarbero: barbero.id,
          fecha: fechaHora,
        );
        if (choque != null && mounted) {
          final continuar = await _preguntarSiGuardaConChoque(choque);
          if (!continuar) {
            setState(() => _guardando = false);
            return;
          }
        }

        final nuevaCita = Cita(
          id: '',
          idBarbero: barbero.id,
          nombreBarbero: barbero.nombre,
          nombreCliente: cliente,
          fecha: fechaHora,
        );
        await repo.crearNuevaCita(nuevaCita);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _cancelar() async {
    setState(() => _guardando = true);
    try {
      await ref
          .read(citaRepositoryProvider)
          .actualizarEstadoCita(widget.cita!.id, EstadoCita.cancelada);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cancelar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuarioActual = ref.watch(usuarioActualProvider).asData?.value;
    final esAdmin = usuarioActual?.esAdmin ?? false;
    final barberos = ref.watch(barberosActivosProvider).asData?.value ?? [];

    final puedeEditar =
        !_esEdicion || widget.cita!.estado == EstadoCita.pendiente;

    // Solo se presenta en el selector un barbero que todavía esté activo.
    String? valorBarbero;
    final idBuscado = _idBarbero ?? (barberos.isNotEmpty ? barberos.first.id : null);
    for (final b in barberos) {
      if (b.id == idBuscado) valorBarbero = b.id;
    }

    final textoFecha = '${_fecha.day}/${_fecha.month}/${_fecha.year}';
    final textoHora =
        '${_hora.hour.toString().padLeft(2, '0')}:${_hora.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: Text(_esEdicion ? 'Editar cita' : 'Nueva cita')),
      body: SafeArea(
        child: ListView(
          padding: AppStyles.paddingPantalla,
          children: [
            // Se registra el nombre con el que aparecerá el cliente en la cita.
            const Text('Nombre del cliente', style: AppStyles.etiqueta),
            const SizedBox(height: 8),
            TextField(
              controller: _clienteController,
              enabled: puedeEditar,
              decoration: const InputDecoration(hintText: 'Ej: Tomás A.'),
            ),
            const SizedBox(height: 16),

            // El usuario elige cuándo recibirá al cliente.
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: puedeEditar ? _elegirFecha : null,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(textoFecha),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: puedeEditar ? _elegirHora : null,
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(textoHora),
                  ),
                ),
              ],
            ),

            // Los administradores pueden asignar la cita a otro barbero.
            if (esAdmin && barberos.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Barbero o Admin asignado', style: AppStyles.etiqueta),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(valorBarbero),
                initialValue: valorBarbero,
                isExpanded: true,
                dropdownColor: AppColors.tarjeta,
                borderRadius: BorderRadius.circular(14),
                elevation: 4,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.acento,
                ),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textoPrincipal,
                ),
                items: [
                  for (final b in barberos)
                    DropdownMenuItem(value: b.id, child: Text(b.nombre)),
                ],
                onChanged: puedeEditar
                    ? (id) => setState(() => _idBarbero = id)
                    : null,
              ),
            ],
            const SizedBox(height: 24),

            // Las acciones disponibles dependen de si se crea o modifica la cita.
            if (puedeEditar) ...[
              ElevatedButton(
                onPressed: _guardando ? null : () => _guardar(barberos),
                child: Text(
                  _guardando
                      ? 'Guardando...'
                      : (_esEdicion ? 'Guardar cambios' : 'Guardar cita'),
                ),
              ),
              const SizedBox(height: 10),
              if (_esEdicion)
                OutlinedButton(
                  onPressed: _guardando ? null : _cancelar,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textoCancelada,
                    side: const BorderSide(color: AppColors.cancelada),
                  ),
                  child: const Text('Cancelar cita'),
                )
              else
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Descartar'),
                ),
            ] else
              const Text(
                'Esta cita ya no está pendiente y no se puede editar.',
                style: AppStyles.subtitulo,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
