import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../data/models/movimiento.dart';
import '../atoms/status_badge.dart';

class MovimientoCard extends StatelessWidget {
  const MovimientoCard({super.key, required this.movimiento, this.onTap});

  final Movimiento movimiento;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final esquema = Theme.of(context).colorScheme;
    final entrada = movimiento.tipo == TipoMovimiento.entrada;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Row(
            children: [
              Icon(
                entrada ? Icons.south_west : Icons.north_east,
                color: entrada ? esquema.primary : esquema.onSurfaceVariant,
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movimiento.productoNombre, style: texto.titleSmall),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      '${formatFecha(movimiento.fecha)} · '
                      '${movimiento.motivo.isEmpty ? "Sin motivo" : movimiento.motivo}',
                      style: texto.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Spacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${entrada ? "+" : "-"}${movimiento.cantidad}',
                    style: texto.titleMedium,
                  ),
                  const SizedBox(height: Spacing.xs),
                  StatusBadge.tipo(movimiento.tipo),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
