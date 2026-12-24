import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/enums.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../molecules/esqueleto_carga.dart';
import '../organisms/estado_view.dart';
import '../organisms/grafico_barras.dart';
import '../organisms/movimiento_card.dart';
import '../templates/lista_template.dart';

class MovimientosPage extends StatelessWidget {
  const MovimientosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovimientosProvider>();
    final productos = context.watch<ProductosProvider>();
    final lista = provider.visibles;

    // Si el producto filtrado ya no existe, el desplegable no puede
    // quedarse con un valor que no esta en su lista.
    final ids = {for (final p in productos.todos) p.id};
    final filtrado =
        ids.contains(provider.filtroProducto) ? provider.filtroProducto : null;
    final texto = Theme.of(context).textTheme;

    return ListaTemplate(
      titulo: 'Movimientos',
      fab: FloatingActionButton.extended(
        heroTag: 'fab-movimientos',
        onPressed: () => context.go('/movimientos/nuevo'),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      hijo: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: Spacing.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${provider.total} movimientos · '
                    '+${provider.unidadesEntrada} / -${provider.unidadesSalida} unidades',
                    style: texto.titleSmall,
                  ),
                  const SizedBox(height: Spacing.lg),
                  GraficoBarras(datos: provider.porTipo),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Row(
            children: [
              for (final t in TipoMovimiento.values)
                Padding(
                  padding: const EdgeInsets.only(right: Spacing.sm),
                  child: FilterChip(
                    label: Text(t.label),
                    selected: provider.filtro == t,
                    onSelected: (_) => provider.filtrar(t),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          // La rubrica pide filtrar el historial por producto ademas de
          // por tipo. Con muchos productos un desplegable cabe mejor que
          // una fila de fichas.
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Producto',
              prefixIcon: Icon(Icons.inventory_2_outlined),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                isExpanded: true,
                value: filtrado,
                onChanged: provider.verProducto,
                items: [
                  const DropdownMenuItem<String?>(
                    child: Text('Todos los productos'),
                  ),
                  for (final p in productos.todos)
                    DropdownMenuItem<String?>(
                      value: p.id,
                      child: Text(p.nombre, overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Spacing.md),
          Expanded(
            // Los mismos cuatro estados que el inventario: cargando,
            // error con Reintentar, vacío y lista.
            child: switch ((provider.cargando, provider.error, lista.isEmpty)) {
              (true, _, _) => const EsqueletoLista(),
              (_, final String e, _) => EstadoView.error(
                  titulo: 'No pudimos cargar los movimientos',
                  detalle: 'Revisa tu conexión o espera un minuto: el '
                      'servidor puede estar despertando.\n$e',
                  reintentar: provider.recargar,
                ),
              (_, _, true) when provider.hayFiltros => EstadoView.vacio(
                  titulo: 'Sin resultados',
                  detalle: 'No hay movimientos que cumplan ese filtro.',
                ),
              (_, _, true) => EstadoView.vacio(
                  titulo: 'Sin movimientos',
                  detalle: 'Registra una entrada o una salida para verla aquí.',
                ),
              _ => ListView.separated(
                  padding: const EdgeInsets.only(bottom: Spacing.xxxl * 2),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: Spacing.md),
                  itemBuilder: (_, i) => MovimientoCard(
                    movimiento: lista[i],
                    onTap: () =>
                        context.go('/productos/${lista[i].productoId}'),
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}
