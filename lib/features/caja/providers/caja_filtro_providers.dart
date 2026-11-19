import 'package:barbershop_app/features/caja/functions/caja_fechas.dart';
import 'package:barbershop_app/features/caja/models/caja_filtro.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

//manejo del periodo actual y fecha actual
class CajaFiltroNotifier extends Notifier<CajaFiltro> {

  @override
  CajaFiltro build() {
    return CajaFiltro(
      periodo: 'Dia', 
      fechaSeleccionada: DateTime.now());
  }

  void cambiarTipoPeriodo(String nuevoPeriodo) {
    state = CajaFiltro(
      periodo: nuevoPeriodo,
      fechaSeleccionada: state.fechaSeleccionada);
  }

  void moverFecha(int cantidad) {
    DateTime nuevaFecha = cambiarPeriodo(
      state.periodo, 
      state.fechaSeleccionada, 
      cantidad);

      state = CajaFiltro(
        periodo: state.periodo, 
        fechaSeleccionada: nuevaFecha);
  }
}

final cajaFiltroProvider = 
  NotifierProvider<CajaFiltroNotifier, CajaFiltro>(
  CajaFiltroNotifier.new
  );