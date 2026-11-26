import 'package:barbershop_app/features/caja/screens/caja_screen.dart';
import 'package:barbershop_app/features/citas/screen/agenda_screen.dart';
import 'package:barbershop_app/features/gastos/screens/gastos_screen.dart';
import 'package:barbershop_app/features/ordenes/screens/agenda_cajero_screen.dart';
import 'package:barbershop_app/features/usuarios/screens/mas_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/core/theme/Colors.dart';
class CustomBottomNav extends StatefulWidget {
  final Usuario usuario;

  const CustomBottomNav({super.key, required this.usuario});

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  int _selectedIndex = 0;

  List<_NavItem> _itemsParaUsuario(Usuario usuario) {
    final agenda = _NavItem(
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      label: 'Agenda',
      pantalla: () => const AgendaScreen(),
    );
    final gastos = _NavItem(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Gastos',
      pantalla: () => const GastosScreen(),
    );
    final mas = _NavItem(
      icon: Icons.more_horiz,
      selectedIcon: Icons.more,
      label: 'Más',
      pantalla: () => const MasScreen(),
    );

    final agendaCajero = _NavItem(
      icon: Icons.list,
      selectedIcon: Icons.more,
      label: 'Agenda',
      pantalla: () => const AgendaCajeroScreen(),
    );

    final caja = _NavItem(
      icon: Icons.account_balance_wallet_outlined, 
      selectedIcon: Icons.account_balance_wallet, 
      label: 'Caja', 
      pantalla: () => const CajaScreen());

    if (usuario.esAdmin) return [agenda, caja, gastos, mas]; 
    if (usuario.atiendeCitas) return [agenda, caja, mas]; 
    if (usuario.puedeCobrar) return [agendaCajero, mas]; 
    return []; 
  }
  void _push(Widget pantalla) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (_) => pantalla,
      
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _itemsParaUsuario(widget.usuario);

    return
    NavigationBarTheme(
      data: NavigationBarThemeData(
         backgroundColor: AppColors.superficieApagada,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          indicatorColor: Colors.transparent,
          iconTheme: const WidgetStatePropertyAll(
            IconThemeData(color: AppColors.textoApagado, size: 26),
          ),
          labelTextStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textoApagado,
            ),
          ),
      ),
    
    child: NavigationBar(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
        _push(items[index].pantalla());
      },
      destinations: [
        for (final item in items)
          NavigationDestination(
            icon: Icon(item.icon),
            selectedIcon: Icon(item.selectedIcon),
            label: item.label,
          ),
      ],
    ));
  }
}
class _NavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget Function() pantalla;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.pantalla,
  });
}