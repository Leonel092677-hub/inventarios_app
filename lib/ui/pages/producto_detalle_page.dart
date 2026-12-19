import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../atoms/status_badge.dart';
import '../organisms/estado_view.dart';
import '../organisms/movimiento_card.dart';

class ProductoDetallePage extends StatelessWidget {
  const ProductoDetallePage({super.key, required this.productoId});

  final String productoId;

  @override
  Widget build(BuildContext context) {
    final producto = context.watch<ProductosProvider>().porId(productoId);
    final movimientos = context.watch<MovimientosProvider>().de(productoId);

    if (producto == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EstadoView.vacio(
          titulo: 'Producto no encontrado',
          detalle: 'Es posible que haya sido eliminado.',
        ),
      );
    }

    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombre),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.go('/inventario/$productoId/editar'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: ListView(
              padding: const EdgeInsets.all(Spacing.lg),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(producto.codigo, style: texto.titleMedium),
                            StatusBadge.stock(producto.estado),
                          ],
                        ),
                        const SizedBox(height: Spacing.lg),
                        _fila(context, 'Existencias',
                            formatCantidad(producto.stock, producto.unidad)),
                        _fila(context, 'Mínimo', '${producto.minimo}'),
                        _fila(context, 'Categoría', producto.categoriaNombre),
                        _fila(context, 'Ubicación',
                            producto.ubicacion ?? 'Sin asignar'),
                        _fila(context, 'Costo unitario',
                            formatMoneda(producto.costo)),
                        _fila(context, 'Valor en bodega',
                            formatMoneda(producto.valorInventario)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.xl),
                Text('Movimientos', style: texto.titleMedium),
                const SizedBox(height: Spacing.md),
                if (movimientos.isEmpty)
                  EstadoView.vacio(
                    titulo: 'Sin movimientos',
                    detalle: 'Este producto todavía no registra entradas ni salidas.',
                  )
                else
                  for (final m in movimientos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.md),
                      child: MovimientoCard(movimiento: m),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fila(BuildContext context, String etiqueta, String valor) {
    final texto = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta, style: texto.bodySmall),
          Text(valor, style: texto.bodyMedium),
        ],
      ),
    );
  }
}
