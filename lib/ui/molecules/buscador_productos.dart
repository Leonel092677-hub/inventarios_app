import 'package:material_ui/material_ui.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/texto.dart';
import '../../data/models/producto.dart';

/// Selección asistida: el usuario no escribe el código, lo elige.
/// Devuelve el objeto completo, no una cadena.
class BuscadorProductos extends StatelessWidget {
  const BuscadorProductos({
    super.key,
    required this.productos,
    required this.onSeleccionado,
    this.inicial,
  });

  final List<Producto> productos;
  final ValueChanged<Producto> onSeleccionado;
  final Producto? inicial;

  static String _texto(Producto p) => '${p.nombre} · ${p.codigo}';

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Producto>(
      displayStringForOption: _texto,
      initialValue: inicial == null
          ? null
          : TextEditingValue(text: _texto(inicial!)),
      optionsBuilder: (valor) {
        final q = valor.text.trim();
        if (q.isEmpty) return productos.take(5);
        return productos.where(
          (p) =>
              contiene(p.nombre, q) ||
              contiene(p.codigo, q) ||
              contiene(p.ubicacion ?? '', q),
        );
      },
      onSelected: onSeleccionado,
      fieldViewBuilder: (context, controlador, foco, onSubmit) {
        return TextFormField(
          controller: controlador,
          focusNode: foco,
          decoration: const InputDecoration(
            labelText: 'Producto',
            prefixIcon: Icon(Icons.inventory_2_outlined),
            helperText: 'Escribe para buscar y elige una sugerencia',
          ),
        );
      },
      optionsViewBuilder: (context, onSeleccion, opciones) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(Radii.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260, maxWidth: 520),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: opciones.length,
                itemBuilder: (_, i) {
                  final p = opciones.elementAt(i);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.xs,
                    ),
                    title: Text(p.nombre),
                    subtitle: Text(
                      '${p.codigo} · ${p.stock} ${p.unidad} disponibles',
                    ),
                    onTap: () => onSeleccion(p),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
