import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../estado/productos_provider.dart';
import '../../estado/tema_provider.dart';
import '../molecules/search_field.dart';
import '../organisms/estado_view.dart';
import '../organisms/producto_card.dart';
import '../templates/lista_template.dart';

class InventarioPage extends StatelessWidget {
  const InventarioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductosProvider>();
    final compacta = context.select<TemaProvider, bool>(
      (t) => t.listaCompacta,
    );
    final lista = productos.visibles;

    return ListaTemplate(
      titulo: 'Inventario',
      fab: FloatingActionButton.extended(
        onPressed: () => context.go('/inventario/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Spacing.sm),
          SearchField(
            valor: productos.busqueda,
            onChanged: productos.buscar,
          ),
          const SizedBox(height: Spacing.md),
          _Resumen(productos: productos),
          const SizedBox(height: Spacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final estado in EstadoStock.values)
                  Padding(
                    padding: const EdgeInsets.only(right: Spacing.sm),
                    child: FilterChip(
                      label: Text(estado.label),
                      selected: productos.filtro == estado,
                      onSelected: (_) => productos.filtrar(estado),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: switch ((productos.cargando, productos.error, lista.isEmpty)) {
              (true, _, _) => const Center(child: CircularProgressIndicator()),
              (_, final String e, _) => EstadoView.error(detalle: e),
              (_, _, true) => EstadoView.vacio(
                  titulo: 'Sin resultados',
                  detalle: 'Prueba con otro texto o quita el filtro.',
                ),
              _ => ListView.separated(
                  padding: const EdgeInsets.only(bottom: Spacing.xxxl * 2),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: Spacing.md),
                  itemBuilder: (_, i) => ProductoCard(
                    producto: lista[i],
                    compacta: compacta,
                    onTap: () => context.go('/inventario/${lista[i].id}'),
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.productos});

  final ProductosProvider productos;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(
            children: [
              Text(valor, style: texto.titleLarge),
              Text(etiqueta,
                  style: texto.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        child: Row(
          children: [
            dato('${productos.totalProductos}', 'Productos'),
            dato('${productos.totalBajos}', 'Stock bajo'),
            dato('${productos.totalAgotados}', 'Agotados'),
            dato(formatMoneda(productos.valorInventario), 'Valor'),
          ],
        ),
      ),
    );
  }
}
