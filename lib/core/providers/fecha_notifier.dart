import 'package:flutter_riverpod/flutter_riverpod.dart';

class MesNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void moverMes(int cantidad) {
    state = DateTime(state.year, state.month + cantidad, 1);
  }
}

class DiaNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void moverDia(int cantidad) {
    state = DateTime(state.year, state.month, state.day + cantidad);
  }
}

final mesProvider = NotifierProvider<MesNotifier, DateTime>(MesNotifier.new);

final diaProvider = NotifierProvider<DiaNotifier, DateTime>(DiaNotifier.new);
