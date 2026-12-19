import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/enums.dart';

enum BadgeTono { neutro, exito, alerta, error }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.texto, this.tono = BadgeTono.neutro});

  factory StatusBadge.stock(EstadoStock estado) => StatusBadge(
        texto: estado.label,
        tono: switch (estado) {
          EstadoStock.disponible => BadgeTono.exito,
          EstadoStock.bajo => BadgeTono.alerta,
          EstadoStock.agotado => BadgeTono.error,
        },
      );

  factory StatusBadge.tipo(TipoMovimiento tipo) => StatusBadge(
        texto: tipo.label,
        tono: tipo == TipoMovimiento.entrada
            ? BadgeTono.exito
            : BadgeTono.neutro,
      );

  final String texto;
  final BadgeTono tono;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (fondo, frente) = switch (tono) {
      BadgeTono.exito => (esquema.secondaryContainer, esquema.onSecondaryContainer),
      BadgeTono.alerta => (esquema.tertiaryContainer, esquema.onTertiaryContainer),
      BadgeTono.error => (esquema.errorContainer, esquema.onErrorContainer),
      BadgeTono.neutro => (esquema.surfaceContainerHighest, esquema.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Text(
        texto,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: frente, fontWeight: FontWeight.w500),
      ),
    );
  }
}
