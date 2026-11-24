import 'package:barbershop_app/core/theme/styles.dart';

import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barbershop_app/features/usuarios/providers/usuario_providers.dart';

class PerfilAdminScreen extends ConsumerStatefulWidget {
  final Usuario usuario;

  const PerfilAdminScreen({super.key, required this.usuario});

  @override
  ConsumerState<PerfilAdminScreen> createState() => _PerfilAdminScreenState();
}

class _PerfilAdminScreenState extends ConsumerState<PerfilAdminScreen> {
  late final TextEditingController _comisionController;

  @override
  void initState() {
    super.initState();
    _comisionController = TextEditingController(
      text: widget.usuario.porcentajeComision.toString(),
    );
  }

  @override
  void dispose() {
    _comisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = widget.usuario;

    return Scaffold(
      appBar: AppBar(title: const Text('Trabajador')),
      body: Padding(
        padding: AppStyles.paddingPantalla,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(usuario.nombre, style: AppStyles.tituloPantalla),
            const SizedBox(height: 4),
            Text(usuario.correo, style: AppStyles.subtitulo),
            const SizedBox(height: 16),
            Text(
              'Roles: ${usuario.roles.map((r) => r.name).join(', ')}',
              style: AppStyles.cuerpo,
            ),
            const SizedBox(height: 4),
            Text(
              'Estado: ${usuario.estaActivo ? 'Activo' : 'Inactivo'}',
              style: AppStyles.cuerpo,
            ),
            const SizedBox(height: 4),
            Text(
              'Comisión actual: ${usuario.porcentajeComision}%',
              style: AppStyles.cuerpo,
            ),
            const SizedBox(height: 32),

            Column(
              children: [
                if (!usuario.puedeCobrar) ...[
                  const Text(
                    'Cambiar comisión',
                    style: AppStyles.tituloSeccion,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _comisionController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nuevo porcentaje',
                      suffixText: '%',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(usuarioRepositoryProvider)
                        .cambiarPorcentajeComisionUsuario(
                          usuario.id,
                          int.parse(_comisionController.text),
                        ),
                    child: const Text('Cambiar'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
