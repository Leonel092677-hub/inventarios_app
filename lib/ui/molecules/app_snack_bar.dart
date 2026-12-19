import 'package:material_ui/material_ui.dart';

void showAppSnackBar(
  BuildContext context,
  String mensaje, {
  bool esError = false,
}) {
  final esquema = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? esquema.errorContainer : null,
        showCloseIcon: true,
      ),
    );
}
