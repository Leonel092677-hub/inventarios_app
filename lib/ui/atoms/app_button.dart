import 'package:material_ui/material_ui.dart';

enum AppButtonStyle { filled, tonal, outlined, text }

/// Un componente de Figma = un widget de lib/ui. El estado de carga
/// vive aquí para que ninguna pantalla pueda enviar dos veces.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.texto,
    this.onPressed,
    this.estilo = AppButtonStyle.filled,
    this.cargando = false,
    this.icono,
  });

  final String texto;
  final VoidCallback? onPressed;
  final AppButtonStyle estilo;
  final bool cargando;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final habilitado = onPressed != null && !cargando;
    final hijo = cargando
        ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(texto);

    final accion = habilitado ? onPressed : null;

    Widget boton;
    switch (estilo) {
      case AppButtonStyle.filled:
        boton = icono != null && !cargando
            ? FilledButton.icon(
                onPressed: accion, icon: Icon(icono), label: hijo)
            : FilledButton(onPressed: accion, child: hijo);
      case AppButtonStyle.tonal:
        boton = FilledButton.tonal(onPressed: accion, child: hijo);
      case AppButtonStyle.outlined:
        boton = OutlinedButton(onPressed: accion, child: hijo);
      case AppButtonStyle.text:
        boton = TextButton(onPressed: accion, child: hijo);
    }

    return Semantics(
      button: true,
      enabled: habilitado,
      label: cargando ? '$texto, guardando' : texto,
      child: boton,
    );
  }
}
