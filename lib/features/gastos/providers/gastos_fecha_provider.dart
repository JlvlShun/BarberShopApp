import 'package:flutter_riverpod/flutter_riverpod.dart';

class GastosFechaNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void moverMes(int cantidad) {
    state = DateTime(state.year, state.month + cantidad, 1);
  }
}

final gastosFechaProvider = NotifierProvider<GastosFechaNotifier, DateTime>(
  GastosFechaNotifier.new,
);
