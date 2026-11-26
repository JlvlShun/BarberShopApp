import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/features/citas/models/cita.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/citas/widgets/calendario_agenda.dart';
import 'package:barbershop_app/features/citas/widgets/cita_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'accion_rapida_sheet.dart';
import 'cita_form_screen.dart';
import 'citas_completadas_screen.dart';
import 'historial_citas_screen.dart';

/// Reúne la agenda del local y permite consultarla por semana o por mes.
class AgendaScreen extends ConsumerStatefulWidget {
  const AgendaScreen({super.key});

  @override
  ConsumerState<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends ConsumerState<AgendaScreen> {
  final GlobalKey _fabKey = GlobalKey();
  bool _menuAbierto = false;
  bool _esMensual = false;
  DateTime _fecha = DateTime.now();
  DateTime? _diaElegido;
  String? _idBarberoFiltro;

  Future<void> _abrirAccionRapida() async {
    double margenInferior = 96;
    double margenDerecho = 16;

    final box = _fabKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      final posicion = box.localToGlobal(Offset.zero);
      final tamanoPantalla = MediaQuery.sizeOf(context);
      margenInferior = tamanoPantalla.height - (posicion.dy + box.size.height);
      margenDerecho = tamanoPantalla.width - (posicion.dx + box.size.width);
    }

    setState(() => _menuAbierto = true);

    await showDialog(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.transparent,
      builder: (_) => AccionRapidaSheet(
        margenInferior: margenInferior,
        margenDerecho: margenDerecho,
      ),
    );

    if (mounted) {
      setState(() => _menuAbierto = false);
    }
  }

  bool _esMismoDia(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<Cita> _filtrarCitas(List<Cita> todas) {
    final soloDia = DateTime(_fecha.year, _fecha.month, _fecha.day);
    final inicio = _esMensual
        ? DateTime(_fecha.year, _fecha.month, 1)
        : soloDia.subtract(Duration(days: soloDia.weekday - 1));
    final fin = _esMensual
        ? DateTime(_fecha.year, _fecha.month + 1, 1)
        : inicio.add(const Duration(days: 7));

    return todas.where((cita) {
      if (_idBarberoFiltro != null && cita.idBarbero != _idBarberoFiltro) {
        return false;
      }
      if (_diaElegido != null) {
        return _esMismoDia(cita.fecha, _diaElegido!);
      }
      return !cita.fecha.isBefore(inicio) && cita.fecha.isBefore(fin);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(usuarioActualProvider).asData?.value;
    if (usuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final esAdmin = usuario.esAdmin;
    final esCajero =
        usuario.puedeCobrar && !usuario.esAdmin && !usuario.atiendeCitas;

    // Los administradores y cajeros ven todas las citas; cada barbero consulta las propias.
    final citasAsync = (esAdmin || esCajero)
        ? ref.watch(citasProvider)
        : ref.watch(citasPorUsuarioProvider(usuario.id));

    final barberos = ref.watch(barberosActivosProvider).asData?.value ?? [];
    final proxima = esCajero
        ? null
        : ref.watch(proximaCitaProvider(usuario.id)).asData?.value;

    return Scaffold(
      floatingActionButton: esCajero
          ? null
          : Visibility(
              visible: !_menuAbierto,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: FloatingActionButton(
                key: _fabKey,
                onPressed: _abrirAccionRapida,
                child: const Icon(Icons.add, size: 28),
              ),
            ),

      bottomNavigationBar: CustomBottomNav(
              usuario: usuario,
            ),
      body: SafeArea(
        child: citasAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error al cargar citas: $e')),
          data: (todas) {
            final citas = _filtrarCitas(todas);

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                // Encabezado de la agenda con acceso rápido al historial.
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            esAdmin ? 'Agenda del local' : 'Agenda',
                            style: AppStyles.tituloPantalla,
                          ),
                          Text(usuario.nombre, style: AppStyles.subtitulo),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final pantalla = esCajero
                            ? const CitasCompletadasScreen()
                            : const HistorialCitasScreen();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => pantalla),
                        );
                      },
                      icon: Icon(
                        esCajero ? Icons.check_circle_outline : Icons.schedule,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Los administradores pueden limitar la agenda a una persona del equipo.
                if (esAdmin && barberos.isNotEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Todos'),
                          selected: _idBarberoFiltro == null,
                          onSelected: (_) {
                            setState(() => _idBarberoFiltro = null);
                          },
                        ),
                        for (final b in barberos) ...[
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: Text(b.nombre),
                            selected: _idBarberoFiltro == b.id,
                            onSelected: (_) {
                              setState(() => _idBarberoFiltro = b.id);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Cambiar aquí permite consultar la agenda completa por semana o por mes.
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Semanal')),
                    ButtonSegment(value: true, label: Text('Mensual')),
                  ],
                  selected: {_esMensual},
                  onSelectionChanged: (valor) {
                    setState(() {
                      _esMensual = valor.single;
                      _diaElegido = null;
                    });
                  },
                ),
                const SizedBox(height: 12),

                // El calendario actualiza el período que se muestra en la lista.
                CalendarioAgenda(
                  esMensual: _esMensual,
                  fechaActual: _fecha,
                  diaElegido: _diaElegido,
                  onCambiarSemana: (paso) {
                    setState(() {
                      _diaElegido = null;
                      _fecha = _fecha.add(Duration(days: paso * 7));
                    });
                  },
                  onElegirDia: (dia) {
                    setState(() {
                      final yaElegido =
                          _diaElegido != null && _esMismoDia(dia, _diaElegido!);
                      _diaElegido = yaElegido ? null : dia;
                      _fecha = dia;
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Cuando existe una próxima cita, se muestra destacada para verla antes.
                if (proxima != null) ...[
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.acento),
                    ),
                    child: ListTile(
                      title: Text(
                        'Próxima: ${proxima.nombreCliente}',
                        style: AppStyles.textoTarjeta,
                      ),
                      subtitle: Text(
                        '${proxima.fecha.hour.toString().padLeft(2, '0')}:${proxima.fecha.minute.toString().padLeft(2, '0')} · ${proxima.nombreBarbero}',
                        style: AppStyles.detalle,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CitaFormScreen(cita: proxima),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // La lista reúne las citas correspondientes al período elegido.
                Text('CITAS (${citas.length})', style: AppStyles.etiqueta),
                const SizedBox(height: 10),

                if (citas.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No hay citas para esta fecha.',
                        textAlign: TextAlign.center,
                        style: AppStyles.subtitulo,
                      ),
                    ),
                  )
                else
                  for (final cita in citas) ...[
                    CitaCard(
                      cita: cita,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CitaFormScreen(cita: cita),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}
