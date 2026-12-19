import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../organisms/grafico_barras.dart';
import '../templates/lista_template.dart';

class ResumenPage extends StatelessWidget {
  const ResumenPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductosProvider>();
    final movimientos = context.watch<MovimientosProvider>();
    final texto = Theme.of(context).textTheme;

    return ListaTemplate(
      titulo: 'Resumen',
      hijo: ListView(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Valor del inventario', style: texto.titleSmall),
                  const SizedBox(height: Spacing.xs),
                  Text(formatMoneda(productos.valorInventario),
                      style: texto.headlineSmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: GraficoBarras(
                titulo: 'Productos por estado',
                datos: productos.porEstado,
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: GraficoBarras(
                titulo: 'Productos por categoría',
                datos: productos.porCategoria,
              ),
            ),
          ),
          const SizedBox(height: Spacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: GraficoBarras(
                titulo: 'Movimientos por tipo',
                datos: movimientos.porTipo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
