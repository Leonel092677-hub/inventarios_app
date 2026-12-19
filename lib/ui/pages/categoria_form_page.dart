import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../data/models/categoria.dart';
import '../../estado/categorias_provider.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/dialogo_confirmar.dart';

/// Alta y edición de una categoría. Con [categoriaId] edita; sin él crea.
class CategoriaFormPage extends StatefulWidget {
  const CategoriaFormPage({super.key, this.categoriaId});

  final String? categoriaId;

  @override
  State<CategoriaFormPage> createState() => _CategoriaFormPageState();
}

class _CategoriaFormPageState extends State<CategoriaFormPage> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  var _guardando = false;
  /// Ojo: no vale «late ... = _huella()». Un late se evalúa la primera
  /// vez que se lee, que sería DESPUÉS de escribir, y entonces nunca
  /// habría cambios. Se fija a mano al abrir la pantalla.
  var _original = '';

  bool get _esEdicion => widget.categoriaId != null;

  String _huella() => '${_nombre.text}|${_descripcion.text}';
  bool get _hayCambios => _huella() != _original;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      final c = context.read<CategoriasProvider>().porId(widget.categoriaId!);
      if (c != null) {
        _nombre.text = c.nombre;
        _descripcion.text = c.descripcion ?? '';
      }
    }
    _original = _huella();
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  Future<void> _salir() async {
    if (_hayCambios) {
      final descartar = await confirmar(
        context,
        titulo: '¿Descartar cambios?',
        detalle: 'Los datos que escribiste no se guardarán.',
        aceptar: 'Descartar',
        peligrosa: true,
      );
      if (!descartar) return;
    }
    if (mounted) context.pop();
  }

  Future<void> _guardar() async {
    if (!(_form.currentState?.validate() ?? false)) return;

    final nombre = _nombre.text.trim();

    final seguro = await confirmar(
      context,
      titulo: '¿Guardar categoría?',
      detalle: _esEdicion
          ? 'Se guardarán los cambios de «$nombre».'
          : 'Se creará la categoría «$nombre».',
      aceptar: 'Guardar',
    );
    if (!seguro || !mounted) return;

    setState(() => _guardando = true);

    final descripcion = _descripcion.text.trim();
    final error = await context.read<CategoriasProvider>().guardar(
          Categoria(
            id: widget.categoriaId ?? '',
            nombre: nombre,
            descripcion: descripcion.isEmpty ? null : descripcion,
          ),
        );

    if (!mounted) return;
    setState(() => _guardando = false);

    if (error != null) {
      // Un nombre repetido devuelve 409 y se muestra tal cual.
      showAppSnackBar(context, error, esError: true);
      return;
    }

    _original = _huella();
    showAppSnackBar(
      context,
      _esEdicion ? 'Categoría actualizada' : 'Categoría guardada',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (listo, _) async {
        if (listo) return;
        await _salir();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_esEdicion ? 'Editar categoría' : 'Nueva categoría'),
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
                      controlador: _nombre,
                      etiqueta: 'Nombre',
                      capitalizacion: TextCapitalization.sentences,
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return 'Escribe un nombre';
                        if (t.length < 3) return 'Usa al menos 3 letras';
                        return null;
                      },
                    ),
                    const SizedBox(height: Spacing.lg),
                    AppTextField(
                      controlador: _descripcion,
                      etiqueta: 'Descripción',
                      capitalizacion: TextCapitalization.sentences,
                      lineas: 2,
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
