import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/breakpoints.dart';

/// Una sola plantilla para los tres anchos de Material 3.
/// Las pantallas no saben en qué dispositivo corren.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navegador});

  final StatefulNavigationShell navegador;

  static const _destinos = [
    (icono: Icons.inventory_2_outlined, activo: Icons.inventory_2, label: 'Inventario'),
    (icono: Icons.swap_vert_outlined, activo: Icons.swap_vert, label: 'Movimientos'),
    (icono: Icons.insights_outlined, activo: Icons.insights, label: 'Resumen'),
    (icono: Icons.person_outline, activo: Icons.person, label: 'Perfil'),
  ];

  void _ir(int indice) => navegador.goBranch(
        indice,
        initialLocation: indice == navegador.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, restricciones) {
        final ancho = anchoDe(restricciones.maxWidth);

        if (ancho == Ancho.compacto) {
          return Scaffold(
            body: navegador,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navegador.currentIndex,
              onDestinationSelected: _ir,
              destinations: [
                for (final d in _destinos)
                  NavigationDestination(
                    icon: Icon(d.icono),
                    selectedIcon: Icon(d.activo),
                    label: d.label,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: navegador.currentIndex,
                onDestinationSelected: _ir,
                extended: ancho == Ancho.expandido,
                labelType: ancho == Ancho.expandido
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                destinations: [
                  for (final d in _destinos)
                    NavigationRailDestination(
                      icon: Icon(d.icono),
                      selectedIcon: Icon(d.activo),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: navegador),
            ],
          ),
        );
      },
    );
  }
}
