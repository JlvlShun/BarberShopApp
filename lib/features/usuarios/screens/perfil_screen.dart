import 'package:barbershop_app/core/theme/styles.dart';
import 'package:barbershop_app/features/autenticacion/screens/restablecer_contrasena_screen.dart';

import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class PerfilScreen extends ConsumerStatefulWidget {
  final Usuario usuario;

  const PerfilScreen({super.key, required this.usuario});

  @override
  ConsumerState<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends ConsumerState<PerfilScreen> {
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
      appBar: AppBar(title: const Text('Perfil')),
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
            ElevatedButton(onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        RestablecerContrasenaScreen(),
                                  ),
                                );
                              }, child: Text("Cambiar Contraseña")) //Cambiar Contraseña de seba
          ],
        ),
      ),
    );
  }
}
