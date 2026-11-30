import 'package:barbershop_app/core/providers/fecha_notifier.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/core/widgets/custom_app_bar.dart';
import 'package:barbershop_app/core/widgets/custom_bottom_nav.dart';
import 'package:barbershop_app/core/utils/string_formatter.dart';
import 'package:barbershop_app/core/widgets/caja_fecha_navegacion.dart';
import 'package:barbershop_app/features/citas/providers/cita_providers.dart';
import 'package:barbershop_app/features/citas/screen/cita_form_screen.dart';
import 'package:barbershop_app/features/citas/screen/historial_citas_screen.dart';
import 'package:barbershop_app/features/citas/widgets/cita_proxima_card.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/ordenes/screens/nuevo_producto_screen.dart';

import '../../../core/widgets/fab_menu_desplegable.dart';
import '../../usuarios/models/usuario.dart';
import '../widgets/cita_card.dart';

class AgendaScreen extends ConsumerWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuarioAsync = ref.watch(usuarioActualProvider);

    return usuarioAsync.when(
      loading: () => CircularProgressIndicator(),
      error: ((error, stack) => Text('$error')),
      data: (usuario) {
        return Scaffold(
          appBar: CustomAppBar(
            titulo: usuario!.esAdmin ? 'Agenda del Local' : 'Agenda',
            subtitulo:
                '${usuario.nombre} - ${usuario.roles.map((r) => r.name).join(', ')}',
            acciones: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: ((context) => HistorialCitasScreen()),
                    ),
                  );
                },
                icon: Icon(Icons.schedule),
              ),
            ],
          ),

          bottomNavigationBar: CustomBottomNav(usuario: usuario),
          floatingActionButton: FabMenuDesplegable(
            opciones: [
              if (usuario.puedeCobrar) ...[
                OpcionFab(
                  icono: Icons.shopping_bag_outlined,
                  titulo: 'Venta de producto',
                  subtitulo: 'con cita o sin ella',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NuevoProductoScreen(),
                      ),
                    );
                  },
                ),
              ],
              OpcionFab(
                icono: Icons.calendar_today_outlined,
                titulo: 'Nueva cita',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CitaFormScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: AgendaScreenBodyWidget(usuarioActual: usuario),
        );
      },
    );
  }
}

class AgendaScreenBodyWidget extends ConsumerStatefulWidget {
  final Usuario usuarioActual;
  const AgendaScreenBodyWidget({super.key, required this.usuarioActual});

  @override
  ConsumerState<AgendaScreenBodyWidget> createState() =>
      _AgendaScreenBodyWidgetState();
}

class _AgendaScreenBodyWidgetState
    extends ConsumerState<AgendaScreenBodyWidget> {
  late String _barberoSeleccionadoId;

  @override
  void initState() {
    super.initState();
    _barberoSeleccionadoId = widget.usuarioActual.id;
  }

  @override
  Widget build(BuildContext context) {
    final fechaSeleccionada = ref.watch(diaProvider);

    final citasAsync = ref.watch(
      citasUsuarioDiaProvider((
        dia: fechaSeleccionada,
        id: _barberoSeleccionadoId,
      )),
    );

    return Padding(
      padding: AppStyles.paddingPantalla,
      child: Column(
        children: [
          SelectorNavegacion(
            textoPeriodo: obtenerTextoPeriodo('Dia', fechaSeleccionada),
            onAnterior: () => ref.read(diaProvider.notifier).moverDia(-1),
            onSiguiente: () => ref.read(diaProvider.notifier).moverDia(1),
          ),
          const SizedBox(height: 12),
          if (widget.usuarioActual.esAdmin) ...[
            ref
                .watch(barberosProvider)
                .when(
                  loading: () => const SizedBox(
                    height: 48,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stack) => Text('$error'),
                  data: (barberos) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: barberos.map((barbero) {
                          final estaSeleccionado =
                              barbero.id == _barberoSeleccionadoId;

                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(barbero.nombre),
                              selected: estaSeleccionado,
                              onSelected: (seleccionado) {
                                if (seleccionado) {
                                  setState(() {
                                    _barberoSeleccionadoId = barbero.id;
                                  });
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
            const SizedBox(height: 16),
          ],
          ref
              .watch(proximaCitaProvider(widget.usuarioActual.id))
              .when(
                data: (citaProxima) {
                  if (citaProxima == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CitaProximaCard(cita: citaProxima),
                  );
                },
                error: (error, stack) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    child: Padding(
                      padding: AppStyles.paddingTarjeta,
                      child: Text('$error'),
                    ),
                  ),
                ),
                loading: () => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    child: Padding(
                      padding: AppStyles.paddingTarjeta,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
                ),
              ),
          Expanded(
            child: citasAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('$error'),
              data: (citas) {
                if (citas.isEmpty) {
                  return const Center(
                    child: Text('No hay citas para este barbero en este día.'),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${mismoDia(fechaSeleccionada, DateTime.now()) ? 'HOY · ' : ''}${citas.length} ${citas.length == 1 ? 'CITA' : 'CITAS'}',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                        ),
                        Text(
                          '${formatearHora(citas.first.fecha)} - ${formatearHora(citas.last.fecha)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemBuilder: (context, index) {
                          final cita = citas[index];
                          return CitaCard(
                            cita: cita,
                            onLongPress: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CitaFormScreen(cita: cita),
                                ),
                              );
                            },
                          );
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                        itemCount: citas.length,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
