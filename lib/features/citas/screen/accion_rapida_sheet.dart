import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/core/theme/styles.dart';
import 'package:material_ui/material_ui.dart';

import 'cita_form_screen.dart';

/// Ofrece accesos rápidos para vender un producto o agendar una cita.
/// Se abre sobre la agenda sin cubrir visualmente el resto de la pantalla.
class AccionRapidaSheet extends StatelessWidget {
  const AccionRapidaSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Tocar fuera del menú permite volver a la agenda.
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              behavior: HitTestBehavior.opaque,
            ),
          ),

          // Las opciones quedan cerca del botón principal para encontrarlas rápido.
          SafeArea(
            child: Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Permite comenzar una venta con o sin una cita existente.
                    _botonFlotante(
                      icono: Icons.shopping_bag_outlined,
                      titulo: 'Venta de producto',
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),

                    // Cierra el menú antes de abrir el formulario de una cita nueva.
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

                    // El botón de cierre ocupa el lugar del botón principal para agregar.
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: Material(
                        color: AppColors.botonPrincipal,
                        borderRadius: BorderRadius.circular(18),
                        clipBehavior: Clip.antiAlias,
                        elevation: 4,
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            color: AppColors.textoBotonPrincipal,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
