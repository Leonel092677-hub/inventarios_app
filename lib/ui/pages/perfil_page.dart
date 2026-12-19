import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../../estado/tema_provider.dart';
import '../templates/lista_template.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<TemaProvider>();
    final productos = context.watch<ProductosProvider>();
    final movimientos = context.watch<MovimientosProvider>();
    final texto = Theme.of(context).textTheme;

    return ListaTemplate(
      titulo: 'Perfil',
      hijo: ListView(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Modo oscuro'),
                  subtitle: const Text('Cambia el tema de toda la aplicación'),
                  value: tema.esOscuro,
                  onChanged: tema.alternarOscuro,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Lista compacta'),
                  subtitle: const Text('Muestra más productos por pantalla'),
                  value: tema.listaCompacta,
                  onChanged: tema.alternarCompacta,
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resumen de bodega', style: texto.titleSmall),
                  const SizedBox(height: Spacing.md),
                  Text('${productos.totalProductos} productos registrados'),
                  Text('${productos.totalBajos} con stock bajo'),
                  Text('${productos.totalAgotados} agotados'),
                  Text('${movimientos.total} movimientos'),
                  Text(
                    'Valor: ${formatMoneda(productos.valorInventario)}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
