import 'package:barbershop_app/core/theme/colors.dart';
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
  late final Set<Rol> _roles;

  @override
  void initState() {
    super.initState();
    _comisionController = TextEditingController(
      text: widget.usuario.porcentajeComision.toString(),
    );
    _roles = widget.usuario.roles.toSet();
  }

  @override
  void dispose() {
    _comisionController.dispose();
    super.dispose();
  }

  Future<void> _guardarRoles() async {
    final usuario = widget.usuario;
    final mensajes = ScaffoldMessenger.of(context);

    if (_roles.isEmpty) {
      mensajes.showSnackBar(
        const SnackBar(content: Text('El usuario debe tener al menos un rol')),
      );
      return;
    }
    if (_roles.contains(Rol.barbero) && usuario.porcentajeComision == 0) {
      mensajes.showSnackBar(
        const SnackBar(
          content: Text('Un barbero necesita una comisión mayor a 0'),
        ),
      );
      return;
    }

    await ref
        .read(usuarioRepositoryProvider)
        .cambiarRolesUsuario(usuario.id, _roles.toList());

    mensajes.showSnackBar(const SnackBar(content: Text('Roles actualizados')));
  }

  @override
  Widget build(BuildContext context) {
    final usuario =
      ref.watch(usuarioPorIdProvider(widget.usuario.id)).value ?? widget.usuario;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuario', style: AppStyles.tituloSeccion),
      ),
      body: Padding(
        padding: AppStyles.paddingPantalla,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(usuario.nombre, style: AppStyles.tituloPantalla),
            const SizedBox(height: 4),
            Text(usuario.correo, style: AppStyles.subtitulo),
            const SizedBox(height: 24),
            
           //text: 'Roles: ${usuario.roles.map((r) => r.name).join(', ')}',
          
          Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'ROLES:   '),
                  TextSpan(
                    text: '${usuario.roles.map((r) => r.name).join(', ')}',
                    style: AppStyles.monto.copyWith(
                      color: AppColors.acentoClaro,
                    ),
                  ),
                ],
              ),
            ),
            

            Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'ESTADO:   '),
                  TextSpan(
                    text: usuario.estaActivo ? 'Activo' : 'Inactivo',
                    style: AppStyles.textoTarjeta.copyWith(
                      color: usuario.estaActivo
                          ? AppColors.textoCompletada
                          : AppColors.textoCancelada,
                    ),
                  ),
                ],
              ),
            ),

            Text.rich(
              TextSpan(
                style: AppStyles.etiqueta,
                children: [
                  const TextSpan(text: 'COMISIÓN ACTUAL:   '),
                  TextSpan(
                    text: '${usuario.porcentajeComision}%',
                    style: AppStyles.monto.copyWith(
                      color: AppColors.acentoClaro,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            if (!usuario.puedeCobrar) ...[
              const Text('Cambiar comisión', style: AppStyles.tituloSeccion),
              const SizedBox(height: 12),
              TextField(
                controller: _comisionController,
                keyboardType: TextInputType.number,
                style: AppStyles.monto,
                cursorColor: AppColors.acento,
                decoration: const InputDecoration(
                  labelText: 'Nuevo porcentaje',
                  hintText: 'Ej: 40',
                  suffixText: '%',
                  suffixStyle: AppStyles.monto,
                ),
              ),
              const SizedBox(height: 20),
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

            const SizedBox(height: 12),
            
            const SizedBox(height: 40),
            const Text('Cambiar Roles', style: AppStyles.tituloSeccion),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Rol.values.map((rol) {
                return FilterChip(
                  label: Text(
                    
                    '${rol.name[0].toUpperCase()}${rol.name.substring(1)}', style: TextStyle(color: AppColors.textoPrincipal),
                  ),
                  selected: _roles.contains(rol),
                  onSelected: (seleccionado) => setState(() {
                    if (seleccionado) {
                      _roles.add(rol);
                    } else {
                      _roles.remove(rol);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _guardarRoles,
              child: const Text('Guardar roles'),
            ),
            const SizedBox(height: 46),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.aviso,
                foregroundColor: AppColors.textoBotonPrincipal,
              ),
              onPressed: () => ref
                  .read(usuarioRepositoryProvider)
                  .cambiarEstadoUsuario(usuario.id, !usuario.estaActivo),
              child: Text(
                usuario.estaActivo
                    ? 'Deshabilitar Usuario'
                    : 'Habilitar Usuario',
              ),
            ),
          ],
        ),
      ),
    );
  }
}