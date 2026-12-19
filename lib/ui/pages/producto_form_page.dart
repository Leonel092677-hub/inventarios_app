import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/producto.dart';
import '../../estado/productos_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';

class ProductoFormPage extends StatefulWidget {
  const ProductoFormPage({super.key, this.productoId});

  final String? productoId;

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _form = GlobalKey<FormState>();
  final _codigo = TextEditingController();
  final _nombre = TextEditingController();
  final _unidad = TextEditingController(text: 'u');
  final _costo = TextEditingController();
  final _minimo = TextEditingController(text: '0');
  final _ubicacion = TextEditingController();
  String? _categoriaId;
  var _inicializado = false;

  static final _patronCodigo = RegExp(r'^IN-\d{4}$');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado || widget.productoId == null) return;
    final p = context.read<ProductosProvider>().porId(widget.productoId!);
    if (p != null) {
      _codigo.text = p.codigo;
      _nombre.text = p.nombre;
      _unidad.text = p.unidad;
      _costo.text = p.costo.toStringAsFixed(2);
      _minimo.text = '${p.minimo}';
      _ubicacion.text = p.ubicacion ?? '';
      _categoriaId = p.categoriaId;
      _inicializado = true;
    }
  }

  @override
  void dispose() {
    for (final c in [_codigo, _nombre, _unidad, _costo, _minimo, _ubicacion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!(_form.currentState?.validate() ?? false) || _categoriaId == null) {
      setState(() {});
      showAppSnackBar(context, 'Revisa los campos marcados en rojo',
          esError: true);
      return;
    }

    final provider = context.read<ProductosProvider>();
    final categoria =
        categoriasDemo.firstWhere((c) => c.id == _categoriaId);

    final error = await provider.guardar(Producto(
      id: widget.productoId ?? '',
      codigo: _codigo.text.trim().toUpperCase(),
      nombre: _nombre.text.trim(),
      categoriaId: categoria.id,
      categoriaNombre: categoria.nombre,
      unidad: _unidad.text.trim().isEmpty ? 'u' : _unidad.text.trim(),
      costo: double.tryParse(_costo.text.trim()) ?? 0,
      minimo: int.tryParse(_minimo.text.trim()) ?? 0,
      ubicacion:
          _ubicacion.text.trim().isEmpty ? null : _ubicacion.text.trim(),
    ));

    if (!mounted) return;
    if (error != null) {
      showAppSnackBar(context, error, esError: true);
      return;
    }
    showAppSnackBar(context, 'Producto guardado');
    context.go('/inventario');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductosProvider>();
    final editando = widget.productoId != null;

    return Scaffold(
      appBar: AppBar(title: Text(editando ? 'Editar producto' : 'Nuevo producto')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  AppTextField(
                    controlador: _codigo,
                    etiqueta: 'Código',
                    ayuda: 'Formato IN-0000',
                    validator: (v) {
                      final t = (v ?? '').trim().toUpperCase();
                      if (t.isEmpty) return 'Este campo es obligatorio';
                      if (!_patronCodigo.hasMatch(t)) {
                        return 'Usa el formato IN-0000';
                      }
                      final repetido = provider.todos.any((p) =>
                          p.codigo.toUpperCase() == t &&
                          p.id != widget.productoId);
                      if (repetido) return 'Ya existe un producto con ese código';
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _nombre,
                    etiqueta: 'Nombre del producto',
                    capitalizacion: TextCapitalization.sentences,
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Este campo es obligatorio'
                        : null,
                  ),
                  const SizedBox(height: Spacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controlador: _unidad,
                          etiqueta: 'Unidad',
                          ayuda: 'u, kg, gl, par…',
                        ),
                      ),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: AppTextField(
                          controlador: _costo,
                          etiqueta: 'Costo unitario',
                          teclado: const TextInputType.numberWithOptions(
                              decimal: true),
                          validator: (v) {
                            final n = double.tryParse((v ?? '').trim());
                            if (n == null) return 'Escribe un número';
                            if (n < 0) return 'No puede ser negativo';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _minimo,
                    etiqueta: 'Stock mínimo',
                    teclado: TextInputType.number,
                    ayuda: 'Debajo de este valor el producto se marca en alerta',
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null) return 'Escribe un número entero';
                      if (n < 0) return 'No puede ser negativo';
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _ubicacion,
                    etiqueta: 'Ubicación',
                    capitalizacion: TextCapitalization.words,
                  ),
                  const SizedBox(height: Spacing.lg),
                  DropdownButtonFormField<String>(
                    initialValue: _categoriaId,
                    decoration: InputDecoration(
                      labelText: 'Categoría',
                      errorText: _categoriaId == null &&
                              _form.currentState?.validate() == false
                          ? 'Selecciona una categoría'
                          : null,
                    ),
                    items: [
                      for (final c in categoriasDemo)
                        DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                    ],
                    onChanged: (v) => setState(() => _categoriaId = v),
                  ),
                  const SizedBox(height: Spacing.xl),
                  AppButton(texto: 'Guardar', onPressed: _guardar),
                  if (editando) ...[
                    const SizedBox(height: Spacing.md),
                    AppButton(
                      texto: 'Eliminar producto',
                      estilo: AppButtonStyle.text,
                      onPressed: () async {
                        final error =
                            await provider.eliminar(widget.productoId!);
                        if (!context.mounted) return;
                        if (error != null) {
                          showAppSnackBar(context, error, esError: true);
                        } else {
                          showAppSnackBar(context, 'Producto eliminado');
                          context.go('/inventario');
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
