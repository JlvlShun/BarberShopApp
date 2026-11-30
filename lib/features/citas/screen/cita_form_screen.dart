import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/catalogo/models/servicio.dart';
import 'package:barbershop_app/features/catalogo/providers/catalogo_providers.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/ordenes/models/orden.dart';
import 'package:barbershop_app/features/ordenes/providers/orden_providers.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CitaFormScreen extends ConsumerStatefulWidget {
  const CitaFormScreen({super.key, this.cita});

  final Cita? cita;

  @override
  ConsumerState<CitaFormScreen> createState() => _CitaFormScreenState();
}

class _CitaFormScreenState extends ConsumerState<CitaFormScreen> {
  final _clienteController = TextEditingController();
  DateTime _fecha = DateTime.now();
  TimeOfDay _hora = TimeOfDay(
    hour: DateTime.now().hour,
    minute: DateTime.now().minute,
  );
  String? _idBarbero;
  bool _guardando = false;

  bool get _esEdicion => widget.cita != null;

  @override
  void initState() {
    super.initState();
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
    final ahora = DateTime.now();
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);

    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha.isBefore(hoy) ? hoy : _fecha,
      firstDate: hoy,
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
      final ahora = DateTime.now();
      final fechaConHora = DateTime(
        _fecha.year,
        _fecha.month,
        _fecha.day,
        elegida.hour,
        elegida.minute,
      );

      if (fechaConHora.isBefore(ahora)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudes elegir una hora que ya pasó')),
        );
        return;
      }
      setState(() => _hora = elegida);
    }
  }

  Future<bool> _preguntarSiGuardaHoraPasada(DateTime fechaFinal) async {
    final h = fechaFinal.hour.toString().padLeft(2, '0');
    final m = fechaFinal.minute.toString().padLeft(2, '0');

    final respuesta = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hora anterior a la actual'),
        content: Text(
          'La hora seleccionada ($h:$m) ya pasó. ¿Deseas guardar la cita igual?',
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

    if (usuarioActual != null && !usuarioActual.esAdmin) {
      return usuarioActual;
    }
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

    if (!_esEdicion && fechaHora.isBefore(DateTime.now())) {
      final continuar = await _preguntarSiGuardaHoraPasada(fechaHora);
      if (!continuar) return;
    }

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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _marcarCorteRealizado(Cita cita) async {
    final serviciosElegidos = await showModalBottomSheet<List<ItemServicio>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _SeleccionarServiciosSheet(),
    );

    if (serviciosElegidos == null || serviciosElegidos.isEmpty || !mounted) {
      return;
    }

    setState(() => _guardando = true);
    try {
      await ref
          .read(ordenRepositoryProvider)
          .completarCita(cita: cita, servicios: serviciosElegidos);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Corte realizado y enviado a caja para cobro.'),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al enviar a caja: $e')));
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error al cancelar: $e')));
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

    String? valorBarbero;
    final idBuscado =
        _idBarbero ?? (barberos.isNotEmpty ? barberos.first.id : null);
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
            const Text('Nombre del cliente', style: AppStyles.etiqueta),
            const SizedBox(height: 8),
            TextField(
              controller: _clienteController,
              enabled: puedeEditar,
              decoration: const InputDecoration(hintText: 'Ej: Tomás A.'),
            ),
            const SizedBox(height: 16),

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
              if (_esEdicion) ...[
                ElevatedButton.icon(
                  onPressed: () =>
                      _guardando ? null : _marcarCorteRealizado(widget.cita!),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.realizada,
                    foregroundColor: AppColors.textoPrincipal,
                  ),
                  icon: const Icon(Icons.content_cut, size: 18),
                  label: const Text('Corte Realizado'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _guardando ? null : _cancelar,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textoCancelada,
                    side: const BorderSide(color: AppColors.cancelada),
                  ),
                  child: const Text('Cancelar cita'),
                ),
              ] else
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Descartar'),
                ),
            ] else
              _mensajeEstadoBloqueado(widget.cita!.estado),
          ],
        ),
      ),
    );
  }

  Widget _mensajeEstadoBloqueado(EstadoCita estado) {
    if (estado == EstadoCita.completada) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.fondoRealizada,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.realizada),
        ),
        child: const Text(
          'Corte realizado · Enviado a caja para cobro.',
          style: TextStyle(
            color: AppColors.textoRealizada,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Text(
      'Cita en progreso',
      style: AppStyles.subtitulo,
      textAlign: TextAlign.center,
    );
  }
}

class _SeleccionarServiciosSheet extends ConsumerStatefulWidget {
  const _SeleccionarServiciosSheet();

  @override
  ConsumerState<_SeleccionarServiciosSheet> createState() =>
      _SeleccionarServiciosSheetState();
}

class _SeleccionarServiciosSheetState
    extends ConsumerState<_SeleccionarServiciosSheet> {
  final Set<String> _idsElegidos = {};
  final _nombreManualController = TextEditingController(text: 'Corte');
  final _precioManualController = TextEditingController();

  @override
  void dispose() {
    _nombreManualController.dispose();
    _precioManualController.dispose();
    super.dispose();
  }

  String _formatearPrecio(int monto) {
    final texto = monto.toString();
    final partes = <String>[];
    for (int i = texto.length; i > 0; i -= 3) {
      final inicio = i - 3 < 0 ? 0 : i - 3;
      partes.insert(0, texto.substring(inicio, i));
    }
    return '\$${partes.join('.')}';
  }

  void _confirmarDesdeCatalogo(List<Servicio> servicios) {
    final elegidos = <ItemServicio>[];
    for (final s in servicios) {
      if (_idsElegidos.contains(s.id)) {
        elegidos.add(ItemServicio.fromCatalogo(s));
      }
    }
    if (elegidos.isEmpty) return;
    Navigator.pop(context, elegidos);
  }

  void _confirmarManual() {
    final nombre = _nombreManualController.text.trim();
    final precio = int.tryParse(_precioManualController.text.trim());
    if (nombre.isEmpty || precio == null || precio <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un servicio y un precio válido.'),
        ),
      );
      return;
    }
    Navigator.pop(context, [
      ItemServicio(
        servicioId: 'manual',
        nombre: nombre,
        precioAplicado: precio,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final serviciosAsync = ref.watch(serviciosActivosProvider);
    final espacioTeclado = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + espacioTeclado),
        child: serviciosAsync.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('Error al cargar servicios: $e'),
          data: (servicios) {
            if (servicios.isEmpty) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Corte Realizado', style: AppStyles.tituloSeccion),
                  const SizedBox(height: 6),
                  const Text(
                    'No hay servicios cargados en el catálogo. Ingresa el servicio para enviarlo a caja:',
                    style: AppStyles.subtitulo,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nombreManualController,
                    decoration: const InputDecoration(
                      labelText: 'Servicio',
                      hintText: 'Ej: Corte clásico',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _precioManualController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio',
                      hintText: 'Ej: 10000',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _confirmarManual,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.realizada,
                      foregroundColor: AppColors.textoPrincipal,
                    ),
                    child: const Text('Enviar a caja'),
                  ),
                ],
              );
            }

            int total = 0;
            for (final s in servicios) {
              if (_idsElegidos.contains(s.id)) {
                total += s.precio;
              }
            }

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Corte Realizado', style: AppStyles.tituloSeccion),
                const SizedBox(height: 4),
                const Text(
                  'Selecciona los servicios realizados para enviar a caja.',
                  style: AppStyles.subtitulo,
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: servicios.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final servicio = servicios[index];
                      final marcado = _idsElegidos.contains(servicio.id);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: marcado,
                          activeColor: AppColors.realizada,
                          title: Text(
                            servicio.nombre,
                            style: AppStyles.textoTarjeta,
                          ),
                          subtitle: Text(
                            _formatearPrecio(servicio.precio),
                            style: AppStyles.detalle,
                          ),
                          onChanged: (valor) {
                            setState(() {
                              if (valor == true) {
                                _idsElegidos.add(servicio.id);
                              } else {
                                _idsElegidos.remove(servicio.id);
                              }
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total servicios', style: AppStyles.etiqueta),
                    Text(_formatearPrecio(total), style: AppStyles.monto),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _idsElegidos.isEmpty
                      ? null
                      : () => _confirmarDesdeCatalogo(servicios),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.realizada,
                    foregroundColor: AppColors.textoPrincipal,
                  ),
                  child: const Text('Enviar a caja'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
