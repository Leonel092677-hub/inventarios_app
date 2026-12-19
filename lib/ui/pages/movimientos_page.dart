import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/enums.dart';
import '../../estado/movimientos_provider.dart';
import '../organisms/estado_view.dart';
import '../organisms/grafico_barras.dart';
import '../organisms/movimiento_card.dart';
import '../templates/lista_template.dart';

class MovimientosPage extends StatelessWidget {
  const MovimientosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MovimientosProvider>();
    final lista = provider.visibles;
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
          Expanded(
            child: lista.isEmpty
                ? EstadoView.vacio(
                    titulo: 'Sin movimientos',
                    detalle: 'Registra una entrada o una salida para verla aquí.',
                  )
                : ListView.separated(
                    padding:
                        const EdgeInsets.only(bottom: Spacing.xxxl * 2),
                    itemCount: lista.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: Spacing.md),
                    itemBuilder: (_, i) => MovimientoCard(
                      movimiento: lista[i],
                      onTap: () =>
                          context.go('/productos/${lista[i].productoId}'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
