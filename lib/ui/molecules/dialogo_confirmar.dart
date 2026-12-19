import 'package:material_ui/material_ui.dart';

/// Un solo diálogo para todas las confirmaciones del diseño: guardar un
/// producto, guardar una categoría, registrar un movimiento, descartar
/// cambios, eliminar y cerrar sesión.
///
/// El diseño usa siempre la misma forma: una pregunta corta, una frase
/// que dice qué va a pasar, y dos acciones de texto. Cuando la acción no
/// se puede deshacer, la segunda va en rojo.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String detalle,
  required String aceptar,
  String cancelar = 'Cancelar',
  bool peligrosa = false,
}) async {
  final esquema = Theme.of(context).colorScheme;

  final respuesta = await showDialog<bool>(
    context: context,
    builder: (dialogo) => AlertDialog(
      title: Text(titulo),
      content: Text(detalle),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogo, false),
          child: Text(cancelar),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogo, true),
          style: peligrosa
              ? TextButton.styleFrom(foregroundColor: esquema.error)
              : null,
          child: Text(aceptar),
        ),
      ],
    ),
  );

  return respuesta ?? false;
}
