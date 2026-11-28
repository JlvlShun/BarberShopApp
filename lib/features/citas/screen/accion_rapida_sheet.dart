import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/ordenes/screens/nuevo_producto_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'cita_form_screen.dart';

class AccionRapidaSheet extends StatelessWidget {
  final double margenInferior;
  final double margenDerecho;

  const AccionRapidaSheet({
    super.key,
    this.margenInferior = 96,
    this.margenDerecho = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
            ),
          ),

          Positioned(
            right: margenDerecho,
            bottom: margenInferior,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _botonFlotante(
                  icono: Icons.shopping_bag_outlined,
                  titulo: 'Venta de producto',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NuevoProductoScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),

                _botonFlotante(
                  icono: Icons.event_available_outlined,
                  titulo: 'Nueva cita',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CitaFormScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                FloatingActionButton(
                  heroTag: null,
                  onPressed: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 26),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _botonFlotante({
    required IconData icono,
    required String titulo,
    String? subtitulo,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.tarjetaDestacada,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, color: AppColors.textoPrincipal, size: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(titulo, style: AppStyles.textoTarjeta),
                  if (subtitulo != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.acentoClaro,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
