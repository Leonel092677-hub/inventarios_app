import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';

/// Componente visual dinámico, construido con widgets del framework
/// para que tome los colores del tema y funcione en modo oscuro.
class GraficoBarras extends StatelessWidget {
  const GraficoBarras({super.key, required this.datos, this.titulo});

  final Map<String, int> datos;
  final String? titulo;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final maximo = datos.values.fold<int>(0, (a, b) => b > a ? b : a);

    if (datos.isEmpty || maximo == 0) {
      return Text('Sin datos para graficar', style: texto.bodySmall);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titulo != null) ...[
          Text(titulo!, style: texto.titleSmall),
          const SizedBox(height: Spacing.md),
        ],
        for (final fila in datos.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.md),
            child: Semantics(
              label: '${fila.key}: ${fila.value}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(fila.key, style: texto.bodySmall),
                      Text('${fila.value}', style: texto.labelLarge),
                    ],
                  ),
                  const SizedBox(height: Spacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.full),
                    child: LinearProgressIndicator(
                      value: fila.value / maximo,
                      minHeight: 8,
                      backgroundColor: esquema.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
