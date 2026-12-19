import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../atoms/app_button.dart';

/// Los tres estados que un prototipo suele olvidar: vacío y error.
class EstadoView extends StatelessWidget {
  const EstadoView({
    super.key,
    required this.icono,
    required this.titulo,
    required this.detalle,
    this.accion,
    this.textoAccion,
  });

  factory EstadoView.vacio({required String titulo, required String detalle}) =>
      EstadoView(
        icono: Icons.inbox_outlined,
        titulo: titulo,
        detalle: detalle,
      );

  factory EstadoView.error({
    required String detalle,
    String titulo = 'Algo salió mal',
    VoidCallback? reintentar,
  }) =>
      EstadoView(
        icono: Icons.error_outline,
        titulo: titulo,
        detalle: detalle,
        accion: reintentar,
        textoAccion: 'Reintentar',
      );

  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback? accion;
  final String? textoAccion;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: esquema.onSurfaceVariant),
            const SizedBox(height: Spacing.lg),
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: Spacing.sm),
            Text(
              detalle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (accion != null) ...[
              const SizedBox(height: Spacing.lg),
              AppButton(
                texto: textoAccion ?? 'Reintentar',
                estilo: AppButtonStyle.tonal,
                onPressed: accion,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
