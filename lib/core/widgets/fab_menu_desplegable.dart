import 'package:material_ui/material_ui.dart';

class OpcionFab {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final VoidCallback onTap;

  const OpcionFab({
    required this.icono,
    required this.titulo,
    this.subtitulo,
    required this.onTap,
  });
}

class FabMenuDesplegable extends StatefulWidget {
  final List<OpcionFab> opciones;

  const FabMenuDesplegable({
    super.key,
    required this.opciones,
  });

  @override
  State<FabMenuDesplegable> createState() => _FabMenuDesplegableState();
}

class _FabMenuDesplegableState extends State<FabMenuDesplegable> {
  bool _abierto = false;

  void _alternarMenu() {
    setState(() => _abierto = !_abierto);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_abierto) ...[
          ...widget.opciones.map(
            (opcion) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BotonOpcionFab(
                opcion: opcion,
                onPresionar: () {
                  setState(() => _abierto = false);
                  opcion.onTap();
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        FloatingActionButton(
          backgroundColor: Colors.grey.shade200,
          foregroundColor: Colors.black87,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onPressed: _alternarMenu,
          child: Icon(_abierto ? Icons.close : Icons.add, size: 28),
        ),
      ],
    );
  }
}

class _BotonOpcionFab extends StatelessWidget {
  final OpcionFab opcion;
  final VoidCallback onPresionar;

  const _BotonOpcionFab({
    required this.opcion,
    required this.onPresionar,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF333D47),
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPresionar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(opcion.icono, color: Colors.white, size: 24),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    opcion.titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  if (opcion.subtitulo != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      opcion.subtitulo!,
                      style: TextStyle(
                        color: Colors.grey.shade300,
                        fontSize: 12,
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
