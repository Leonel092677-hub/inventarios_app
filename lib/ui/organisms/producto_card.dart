import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/producto.dart';
import '../atoms/status_badge.dart';

class ProductoCard extends StatelessWidget {
  const ProductoCard({
    super.key,
    required this.producto,
    this.onTap,
    this.compacta = false,
  });

  final Producto producto;
  final VoidCallback? onTap;
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Padding(
          padding: EdgeInsets.all(compacta ? Spacing.md : Spacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(producto.nombre, style: texto.titleMedium),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      '${producto.codigo} · ${producto.categoriaNombre}',
                      style: texto.bodySmall,
                    ),
                    if (!compacta) ...[
                      const SizedBox(height: Spacing.sm),
                      Text(
                        '${formatCantidad(producto.stock, producto.unidad)}'
                        ' · mínimo ${producto.minimo}'
                        ' · ${formatMoneda(producto.valorInventario)}',
                        style: texto.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Spacing.md),
              StatusBadge.stock(producto.estado),
            ],
          ),
        ),
      ),
    );
  }
}
