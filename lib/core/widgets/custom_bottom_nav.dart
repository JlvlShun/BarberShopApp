import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';

class CustomBottomNav extends StatelessWidget {
  final Usuario usuario;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const CustomBottomNav({
    super.key,
    required this.usuario,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final esAdmin = usuario.esAdmin;
    final esCajero = !esAdmin && usuario.puedeCobrar;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: [
        if (esCajero)
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Agenda',
          )
        else
          const NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Caja',
          ),
        if (esAdmin)
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Gastos',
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
