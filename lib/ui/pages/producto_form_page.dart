import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/producto.dart';
import '../../estado/categorias_provider.dart';
import '../../estado/productos_provider.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/dialogo_confirmar.dart';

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
  final _descripcion = TextEditingController();
  final _precio = TextEditingController();
  final _minimo = TextEditingController(text: '0');
  final _unidad = TextEditingController(text: 'u');
  final _ubicacion = TextEditingController();
  String? _categoriaId;
  var _inicializado = false;
  var _guardando = false;

  /// Copia de lo que había al abrir, para saber si el usuario escribió
  /// algo y avisarle antes de salir sin guardar.
  /// Ojo: no vale «late ... = _huella()». Un late se evalúa la primera
  /// vez que se lee, que sería DESPUÉS de escribir, y entonces nunca
  /// habría cambios. Se fija a mano al abrir la pantalla.
  var _original = '';

  /// Los códigos del diseño son ELE-0031, HER-0012, EPP-0007: tres o
  /// cuatro letras, un guion y cuatro dígitos.
  static final _patronCodigo = RegExp(r'^[A-Z]{2,4}-\d{3,5}$');

  List<TextEditingController> get _campos => [
        _codigo,
        _nombre,
        _descripcion,
        _precio,
        _minimo,
        _unidad,
        _ubicacion,
      ];

  String _huella() =>
      '${_campos.map((c) => c.text).join('|')}|${_categoriaId ?? ''}';

  bool get _hayCambios => _huella() != _original;

  @override
  void initState() {
    super.initState();
    // Producto nuevo: la huella de partida es el formulario en blanco.
    _original = _huella();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado || widget.productoId == null) return;
    final p = context.read<ProductosProvider>().porId(widget.productoId!);
    if (p != null) {
      _codigo.text = p.codigo;
      _nombre.text = p.nombre;
      _descripcion.text = p.descripcion ?? '';
      _precio.text = p.costo.toStringAsFixed(2);
      _minimo.text = '${p.minimo}';
      _unidad.text = p.unidad;
      _ubicacion.text = p.ubicacion ?? '';
      _categoriaId = p.categoriaId;
      _inicializado = true;
      // Editando: lo que vino de la API es lo «sin cambios».
      _original = _huella();
    }
  }

  @override
  void dispose() {
    for (final c in _campos) {
      c.dispose();
    }
    super.dispose();
  }

  /// Antes de salir sin guardar: "¿Descartar cambios?".
  Future<bool> _puedeSalir() async {
    if (!_hayCambios) return true;
    return confirmar(
      context,
      titulo: '¿Descartar cambios?',
      detalle: 'Los datos que escribiste no se guardarán.',
      aceptar: 'Descartar',
      peligrosa: true,
    );
  }

  Future<void> _salir() async {
    if (await _puedeSalir() && mounted) context.go('/productos');
  }

  Future<void> _guardar() async {
    if (!(_form.currentState?.validate() ?? false) || _categoriaId == null) {
      setState(() {});
      showAppSnackBar(context, 'Revisa los campos marcados en rojo',
          esError: true);
      return;
    }

    final editando = widget.productoId != null;
    final nombre = _nombre.text.trim();
    final codigo = _codigo.text.trim().toUpperCase();

    // El diseño confirma todo guardado antes de tocar la API.
    final seguro = await confirmar(
      context,
      titulo: '¿Guardar producto?',
      detalle: editando
          ? 'Se guardarán los cambios de «$nombre».'
          : 'Se creará «$nombre» con el código $codigo.',
      aceptar: 'Guardar',
    );
    if (!seguro || !mounted) return;

    setState(() => _guardando = true);

    final categoria = context.read<CategoriasProvider>().porId(_categoriaId!);
    final descripcion = _descripcion.text.trim();
    final ubicacion = _ubicacion.text.trim();

    final error = await context.read<ProductosProvider>().guardar(Producto(
          id: widget.productoId ?? '',
          codigo: codigo,
          nombre: nombre,
          categoriaId: categoria?.id ?? _categoriaId!,
          categoriaNombre: categoria?.nombre ?? '',
          unidad: _unidad.text.trim().isEmpty ? 'u' : _unidad.text.trim(),
          costo: double.tryParse(_precio.text.trim()) ?? 0,
          minimo: int.tryParse(_minimo.text.trim()) ?? 0,
          descripcion: descripcion.isEmpty ? null : descripcion,
          ubicacion: ubicacion.isEmpty ? null : ubicacion,
        ));

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      // Un código repetido llega aquí como 409 con el texto de la API.
      showAppSnackBar(context, error, esError: true);
      return;
    }

    _original = _huella();
    showAppSnackBar(context, 'Producto guardado');
    context.go('/productos');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductosProvider>();
    final categorias = context.watch<CategoriasProvider>().todas;
    final editando = widget.productoId != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (listo, _) async {
        if (listo) return;
        await _salir();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(editando ? 'Editar producto' : 'Nuevo producto'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _salir,
          ),
        ),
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
                      ayuda: 'Formato ABC-0000',
                      validator: (v) {
                        final t = (v ?? '').trim().toUpperCase();
                        if (t.isEmpty) return 'Este campo es obligatorio';
                        if (!_patronCodigo.hasMatch(t)) {
                          return 'Usa el formato ABC-0000';
                        }
                        final repetido = provider.todos.any((p) =>
                            p.codigo.toUpperCase() == t &&
                            p.id != widget.productoId);
                        if (repetido) {
                          return 'Ya existe un producto con ese código.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      controlador: _nombre,
                      etiqueta: 'Nombre',
                      capitalizacion: TextCapitalization.sentences,
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? 'Este campo es obligatorio'
                          : null,
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      controlador: _descripcion,
                      etiqueta: 'Descripción',
                      capitalizacion: TextCapitalization.sentences,
                      lineas: 2,
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      controlador: _precio,
                      etiqueta: 'Precio',
                      teclado:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final n = double.tryParse((v ?? '').trim());
                        if (n == null) return 'Escribe un número';
                        if (n < 0) return 'No puede ser negativo';
                        return null;
                      },
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      controlador: _minimo,
                      etiqueta: 'Stock mínimo',
                      teclado: TextInputType.number,
                      ayuda: 'El stock cambia solo con movimientos.',
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null) return 'Escribe un número entero';
                        if (n < 0) return 'No puede ser negativo';
                        return null;
                      },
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
                        for (final c in categorias)
                          DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                      ],
                      onChanged: (v) => setState(() => _categoriaId = v),
                    ),
                    const SizedBox(height: Spacing.lg),
                    // La unidad y la ubicacion no salen en el Figma, pero
                    // la API las guarda y el detalle las muestra.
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
                            controlador: _ubicacion,
                            etiqueta: 'Ubicación',
                            capitalizacion: TextCapitalization.words,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _guardando ? null : _salir,
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: Spacing.sm),
                        FilledButton(
                          onPressed: _guardando ? null : _guardar,
                          child: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
