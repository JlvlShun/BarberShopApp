import 'package:barbershop_app/core/theme/colors.dart';
import 'package:barbershop_app/features/caja/screens/caja_screen.dart';
import 'package:barbershop_app/features/citas/screen/agenda_screen.dart';
import 'package:barbershop_app/features/gastos/screens/gastos_screen.dart';
import 'package:barbershop_app/features/ordenes/screens/agenda_cajero_screen.dart';
import 'package:barbershop_app/features/usuarios/models/usuario.dart';
import 'package:barbershop_app/features/usuarios/screens/mas_screen.dart';
import 'package:material_ui/material_ui.dart';

class CustomBottomNav extends StatelessWidget {
  final Usuario usuario;

  const CustomBottomNav({super.key, required this.usuario});

  List<_NavItem> _itemsParaUsuario(Usuario usuario) {
    final agenda = _NavItem(
      id: 'agenda',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      label: 'Agenda',
      pantalla: () => const AgendaScreen(),
    );
    final cobros = _NavItem(
      id: 'cobros',
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale,
      label: 'Cobros',
      pantalla: () => const AgendaCajeroScreen(),
    );
    final caja = _NavItem(
      id: 'caja',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
      label: 'Caja',
      pantalla: () => const CajaScreen(),
    );
    final gastos = _NavItem(
      id: 'gastos',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      label: 'Gastos',
      pantalla: () => const GastosScreen(),
    );
    final mas = _NavItem(
      id: 'mas',
      icon: Icons.more_horiz,
      selectedIcon: Icons.more_horiz,
      label: 'Más',
      pantalla: () => const MasScreen(),
    );
    final agendaCajero = _NavItem(
      id: 'cobros',
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale,
      label: 'Cobros',
      pantalla: () => const AgendaCajeroScreen(),
    );

    if (usuario.esAdmin) return [agenda, cobros, caja, gastos, mas];
    if (usuario.atiendeCitas) return [agenda, caja, mas];
    if (usuario.puedeCobrar) return [agendaCajero, mas];
    return [];
  }

  int _indiceActual(BuildContext context, List<_NavItem> items) {
    String idActual = 'agenda';
    if (context.findAncestorWidgetOfExactType<AgendaCajeroScreen>() != null) {
      idActual = 'cobros';
    } else if (context.findAncestorWidgetOfExactType<CajaScreen>() != null) {
      idActual = 'caja';
    } else if (context.findAncestorWidgetOfExactType<GastosScreen>() != null) {
      idActual = 'gastos';
    } else if (context.findAncestorWidgetOfExactType<MasScreen>() != null) {
      idActual = 'mas';
    }

    final idx = items.indexWhere((item) => item.id == idActual);
    return idx >= 0 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    final items = _itemsParaUsuario(usuario);
    if (items.length < 2) return const SizedBox.shrink();

    final indiceActual = _indiceActual(context, items);

    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: AppColors.superficieApagada,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((estados) {
          final activo = estados.contains(WidgetState.selected);
          return IconThemeData(
            color: activo ? AppColors.acentoClaro : AppColors.textoApagado,
            size: 25,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((estados) {
          final activo = estados.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: activo ? AppColors.acentoClaro : AppColors.textoApagado,
          );
        }),
      ),
      child: NavigationBar(
        selectedIndex: indiceActual,
        onDestinationSelected: (index) {
          if (index == indiceActual) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => items[index].pantalla()),
          );
        },
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Widget Function() pantalla;

  const _NavItem({
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.pantalla,
  });
}
