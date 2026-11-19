import 'package:barbershop_app/features/caja/providers/caja_providers.dart';
import 'package:flutter/material.dart';

import 'package:barbershop_app/features/caja/functions/caja_fechas.dart';
import 'package:barbershop_app/features/caja/providers/caja_filtro_providers.dart';
// importamos firestore para conectarnos con la base de datos
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CajaScreen extends ConsumerStatefulWidget {
  const CajaScreen({super.key});

  @override
  ConsumerState<CajaScreen> createState() => _CajaScreenState();
}

class _CajaScreenState extends ConsumerState<CajaScreen> {
  @override
  Widget build(BuildContext context) {
    final filtro = ref.watch(cajaFiltroProvider);

    final rango = obtenerInicioFin(
      filtro.periodo, 
      filtro.fechaSeleccionada);

    final ventasAsync = ref.watch(
      transaccionesPorFechaProvider((rango['inicio']!, rango['fin']!))
    );

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 57, 126, 114),

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Caja',
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
            Text(
              'Brayan * Dueño',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () {
                ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Dia');
            },
            child: Text(
              'Dia',
              style: TextStyle(
                color: filtro.periodo == 'Dia' ? Colors.deepPurple : Colors.white54,
              ),
            ),
          ),

          TextButton(
            onPressed: () {
                ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Semana');
            },
            child: Text(
              'Semana',
              style: TextStyle(
                color: filtro.periodo == 'Semana' ? Colors.deepPurple : Colors.white54,
              ),
            ),
          ),

          TextButton(
            onPressed: () { 
                ref.read(cajaFiltroProvider.notifier).cambiarTipoPeriodo('Mes');
            },
            child: Text(
              'Mes',
              style: TextStyle(
                color: filtro.periodo == 'Mes' ? Colors.deepPurple : Colors.white54,
              ),
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    ref.read(cajaFiltroProvider.notifier).moverFecha(-1);
                  },
                  icon: Icon(Icons.chevron_left),
                ),

                Expanded(
                  child: Center(
                    child: Text(
                      obtenerTextoPeriodo(filtro.periodo, filtro.fechaSeleccionada),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),

                IconButton(
                  onPressed: () {
                    ref.read(cajaFiltroProvider.notifier).moverFecha(1);
                  },
                  icon: Icon(Icons.chevron_right),
                ),
              ],
            ),

            const SizedBox(height: 20),
            
            ventasAsync.when(
              loading: () => const CircularProgressIndicator(),

              error: (error, stackTrace) => Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.red),
                  ),

              data: (snapshot) {
                  final ventas = snapshot.docs;

                  int cantidadCortes = 0;

                for (var venta in ventas) {
                  if (venta['tipo'] == 'corte') {
                    cantidadCortes++;
                  }
                }
                int efectivo = 0;

                for (var venta in ventas) {
                  if (venta['metodoPago'] == 'efectivo') {
                    efectivo += venta['montoTotal'] as int;
                  }
                }

                int dineroTotal = 0;

                for (var venta in ventas) {
                  dineroTotal += venta['montoTotal'] as int;
                }

                int cantidadVentasProducto = 0;

                for (var venta in ventas) {
                  if (venta['tipo'] == 'producto') {
                    cantidadVentasProducto++;
                  }
                }

                int dineroTotalVentasProductos = 0;

                for (var venta in ventas) {
                  if (venta['tipo'] == 'producto') {
                    dineroTotalVentasProductos += venta['montoTotal'] as int;
                  }
                }
                
                return Column(
                  children: [
                    SizedBox(
                      width: 300,
                      height: 200,
                      child: Card(
                        elevation: 4,
                        child: Center(
                          child: Text(
                            'Dinero esperado en caja: $efectivo',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 100,
                            child: Card(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '\$$dineroTotal',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    Center(
                                      child: Text(
                                        '$cantidadCortes cortes realizados',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        Expanded(
                          child: SizedBox(
                            height: 100,
                            child: Card(
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Ventas \$$dineroTotalVentasProductos',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                    Center(
                                      child: Text(
                                        '$cantidadVentasProducto productos vendidos',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 100,
                            child: Card(
                              child: Center(
                                child: Text(
                                  'Gastos',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
