import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';

/// En pantallas anchas una lista a todo lo ancho obliga a recorrer
/// líneas demasiado largas: se acota y se centra.
class ListaTemplate extends StatelessWidget {
  const ListaTemplate({
    super.key,
    required this.titulo,
    required this.hijo,
    this.acciones,
    this.fab,
  });

  final String titulo;
  final Widget hijo;
  final List<Widget>? acciones;
  final Widget? fab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo), actions: acciones),
      floatingActionButton: fab,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
              child: hijo,
            ),
          ),
        ),
      ),
    );
  }
}
