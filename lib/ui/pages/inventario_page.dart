import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../estado/categorias_provider.dart';
import '../../estado/productos_provider.dart';
import '../../estado/sesion_provider.dart';
import '../../estado/tema_provider.dart';
import '../molecules/search_field.dart';
import '../molecules/esqueleto_carga.dart';
import '../organisms/estado_view.dart';
import '../organisms/producto_card.dart';
import '../templates/lista_template.dart';

class InventarioPage extends StatelessWidget {
  const InventarioPage({super.key});

  /// El embudo del diseño: filtra por estado de stock, que es lo que no
  /// cabe en las fichas de categoría.
  Future<void> _abrirFiltroEstado(BuildContext context) async {
    final productos = context.read<ProductosProvider>();

    await showModalBottomSheet<void>(
      context: context,
      builder: (hoja) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(Spacing.lg),
              child: Text('Filtrar por estado'),
            ),
            ListTile(
              title: const Text('Todos los estados'),
              trailing: productos.filtro == null
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                if (productos.filtro != null) {
                  productos.filtrar(productos.filtro);
                }
                Navigator.pop(hoja);
              },
            ),
            for (final estado in EstadoStock.values)
              ListTile(
                title: Text(estado.label),
                trailing: productos.filtro == estado
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  if (productos.filtro != estado) productos.filtrar(estado);
                  Navigator.pop(hoja);
                },
              ),
            const SizedBox(height: Spacing.md),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductosProvider>();
    final categorias = context.watch<CategoriasProvider>().todas;
    final compacta = context.select<TemaProvider, bool>(
      (t) => t.listaCompacta,
    );
    final puedeEditar = context.watch<SesionProvider>().puedeEditarCatalogo;
    final lista = productos.visibles;

    return ListaTemplate(
      titulo: 'Productos',
      acciones: [
        IconButton(
          tooltip: 'Filtrar por estado',
          icon: Icon(
            productos.filtro == null
                ? Icons.filter_list
                : Icons.filter_list_off,
          ),
          onPressed: () => _abrirFiltroEstado(context),
        ),
      ],
      // El BODEGUERO consulta el inventario, pero no lo modifica.
      fab: puedeEditar
          ? FloatingActionButton.extended(
              heroTag: 'fab-productos',
              onPressed: () => context.go('/productos/nuevo'),
              icon: const Icon(Icons.add),
              label: const Text('Agregar'),
            )
          : null,
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Spacing.sm),
          SearchField(
            valor: productos.busqueda,
            onChanged: productos.buscar,
            sugerencia: 'Buscar por nombre o código',
          ),
          const SizedBox(height: Spacing.md),
          _Resumen(productos: productos),
          const SizedBox(height: Spacing.md),
          // Fichas de categoría, como en el diseño: «Todos» y una por
          // cada categoría que exista.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Spacing.sm),
                  child: FilterChip(
                    label: const Text('Todos'),
                    selected: productos.filtroCategoria == null,
                    onSelected: (_) => productos.filtrarCategoria(null),
                  ),
                ),
                for (final c in categorias)
                  Padding(
                    padding: const EdgeInsets.only(right: Spacing.sm),
                    child: FilterChip(
                      label: Text(c.nombre),
                      selected: productos.filtroCategoria == c.id,
                      onSelected: (marcada) => productos
                          .filtrarCategoria(marcada ? c.id : null),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: switch ((productos.cargando, productos.error, lista.isEmpty)) {
              (true, _, _) => const EsqueletoLista(),
              (_, final String e, _) => EstadoView.error(
                  titulo: 'No pudimos cargar los datos',
                  detalle: 'Revisa tu conexión o espera un minuto: el '
                      'servidor puede estar despertando.\n$e',
                  reintentar: productos.recargar,
                ),
              // Vacío por un filtro no es lo mismo que vacío de verdad.
              (_, _, true) when productos.hayFiltros => EstadoView.vacio(
                  titulo: 'Sin resultados',
                  detalle: 'Prueba con otro texto o quita el filtro.',
                ),
              (_, _, true) => EstadoView.vacio(
                  titulo: 'Aún no hay productos',
                  detalle: 'Cuando registres el primero, aparecerá aquí.',
                ),
              _ => ListView.separated(
                  padding: const EdgeInsets.only(bottom: Spacing.xxxl * 2),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: Spacing.md),
                  itemBuilder: (_, i) => ProductoCard(
                    producto: lista[i],
                    compacta: compacta,
                    onTap: () => context.go('/productos/${lista[i].id}'),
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

    // El valor del inventario crece con el catalogo y en pantallas
    // estrechas no cabe. Se encoge para seguir en una linea en lugar de
    // partirse por la mitad, que es como quedaba antes.
    Widget dato(String valor, String etiqueta) => Expanded(
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  valor,
                  style: texto.titleLarge,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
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
