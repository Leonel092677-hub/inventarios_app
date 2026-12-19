import 'package:material_ui/material_ui.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.valor,
    required this.onChanged,
    this.sugerencia = 'Buscar por nombre, código o ubicación',
  });

  final String valor;
  final ValueChanged<String> onChanged;
  final String sugerencia;

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      hintText: sugerencia,
      onChanged: onChanged,
      leading: const Icon(Icons.search),
      elevation: const WidgetStatePropertyAll(0),
    );
  }
}
