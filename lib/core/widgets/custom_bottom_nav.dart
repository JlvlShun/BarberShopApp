import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';

class CustomBottomNav extends StatelessWidget {
  final Rol rol;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const CustomBottomNav({
    super.key,
    required this.rol,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final esAdmin = rol == Rol.admin;
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: [
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          selectedIcon: Icon(Icons.account_balance_wallet),
          label: 'Caja',
        ),
        NavigationDestination(
          icon: Icon(esAdmin ? Icons.more_horiz : Icons.person_outline),
          selectedIcon: Icon(esAdmin ? Icons.more : Icons.person),
          label: esAdmin ? 'Más' : 'perfil',
        ),
        //cerrar sesion por ahora
        const NavigationDestination(icon: Icon(Icons.logout), label: 'Salir'),
      ],
    );
  }
}

/*
import 'package:barbershop_app/features/autenticacion/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomBottomNav extends ConsumerWidget {
  final String text;
  const CustomBottomNav({
    super.key,
    this.text = 'BOTTOM NAVIGATION PLACEHOLDER',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authRepositoryProvider);
    return Container(
      height: 65,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.black, width: 1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10.0,
            children: [
              IconButton(
                onPressed: () => auth.cerrarSesion(),
                icon: Icon(Icons.logout),
                color: Colors.red,
                style: IconButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(5.0)),
                    side: BorderSide(color: Colors.black, width: 2.0),
                  ),
                ),
                tooltip: 'Cerrar Sesión',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
*/
