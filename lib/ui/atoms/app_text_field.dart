import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controlador,
    required this.etiqueta,
    this.ayuda,
    this.validator,
    this.teclado,
    this.capitalizacion = TextCapitalization.none,
    this.lineas = 1,
    this.prefijo,
  });

  final TextEditingController controlador;
  final String etiqueta;
  final String? ayuda;
  final String? Function(String?)? validator;
  final TextInputType? teclado;
  final TextCapitalization capitalizacion;
  final int lineas;
  final Widget? prefijo;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controlador,
      validator: validator,
      keyboardType: teclado,
      textCapitalization: capitalizacion,
      maxLines: lineas,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: etiqueta,
        helperText: ayuda,
        prefixIcon: prefijo,
      ),
    );
  }
}
