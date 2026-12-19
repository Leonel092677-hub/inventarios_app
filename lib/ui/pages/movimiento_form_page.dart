import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/spacing.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/enums.dart';
import '../../data/models/movimiento.dart';
import '../../data/models/producto.dart';
import '../../estado/movimientos_provider.dart';
import '../../estado/productos_provider.dart';
import '../atoms/app_button.dart';
import '../atoms/app_text_field.dart';
import '../molecules/app_snack_bar.dart';
import '../molecules/dialogo_confirmar.dart';
import '../molecules/buscador_productos.dart';

class MovimientoFormPage extends StatefulWidget {
  const MovimientoFormPage({super.key});

  @override
  State<MovimientoFormPage> createState() => _MovimientoFormPageState();
}

class _MovimientoFormPageState extends State<MovimientoFormPage> {
  final _form = GlobalKey<FormState>();
  final _cantidad = TextEditingController();
  final _motivo = TextEditingController();
  final _responsable = TextEditingController();
  Producto? _producto;
  var _tipo = TipoMovimiento.entrada;
  var _fecha = DateTime.now();

  @override
  void dispose() {
    _cantidad.dispose();
    _motivo.dispose();
    _responsable.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_producto == null) {
      showAppSnackBar(context, 'Elige un producto de la lista', esError: true);
      return;
    }
    if (!(_form.currentState?.validate() ?? false)) return;

    final cantidad = int.parse(_cantidad.text.trim());
    final esEntrada = _tipo == TipoMovimiento.entrada;

    // El diseño confirma el movimiento antes de mandarlo, y recuerda que
    // no hay vuelta atrás.
    final seguro = await confirmar(
      context,
      titulo: esEntrada ? '¿Registrar la entrada?' : '¿Registrar la salida?',
      detalle: esEntrada
          ? 'Se sumarán $cantidad ${_producto!.unidad} a '
              '«${_producto!.nombre}». Los movimientos no se pueden editar '
              'ni eliminar.'
          : 'Se restarán $cantidad ${_producto!.unidad} de '
              '«${_producto!.nombre}». Los movimientos no se pueden editar '
              'ni eliminar.',
      aceptar: 'Registrar',
    );
    if (!seguro || !mounted) return;

    final provider = context.read<MovimientosProvider>();
    final error = await provider.registrar(Movimiento(
      id: '',
      productoId: _producto!.id,
      productoNombre: _producto!.nombre,
      tipo: _tipo,
      cantidad: cantidad,
      fecha: _fecha,
      motivo: _motivo.text.trim(),
      responsable: _responsable.text.trim(),
    ));

    if (!mounted) return;
    if (error != null) {
      showAppSnackBar(context, error, esError: true);
      return;
    }
    showAppSnackBar(
      context,
      _tipo == TipoMovimiento.entrada
          ? 'Entrada registrada. El stock subió.'
          : 'Salida registrada. El stock bajó.',
    );
    context.go('/movimientos');
  }

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<ProductosProvider>().todos;
    final enviando =
        context.select<MovimientosProvider, bool>((p) => p.enviando);
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo movimiento')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  BuscadorProductos(
                    productos: productos,
                    onSeleccionado: (p) => setState(() => _producto = p),
                  ),
                  if (_producto != null) ...[
                    const SizedBox(height: Spacing.sm),
                    Text(
                      'Disponible: '
                      '${formatCantidad(_producto!.stock, _producto!.unidad)}',
                      style: texto.bodySmall,
                    ),
                  ],
                  const SizedBox(height: Spacing.lg),
                  SegmentedButton<TipoMovimiento>(
                    segments: const [
                      ButtonSegment(
                        value: TipoMovimiento.entrada,
                        label: Text('Entrada'),
                        icon: Icon(Icons.south_west),
                      ),
                      ButtonSegment(
                        value: TipoMovimiento.salida,
                        label: Text('Salida'),
                        icon: Icon(Icons.north_east),
                      ),
                    ],
                    selected: {_tipo},
                    onSelectionChanged: (s) =>
                        setState(() => _tipo = s.first),
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _cantidad,
                    etiqueta: 'Cantidad',
                    teclado: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null) return 'Escribe un número entero';
                      if (n <= 0) return 'Debe ser mayor que cero';
                      if (_tipo == TipoMovimiento.salida &&
                          _producto != null &&
                          n > _producto!.stock) {
                        return 'Stock insuficiente. Disponible: ${_producto!.stock}.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: Spacing.lg),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: const Text('Fecha'),
                    subtitle: Text(formatFecha(_fecha)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final elegida = await showDatePicker(
                        context: context,
                        initialDate: _fecha,
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now().add(const Duration(days: 1)),
                      );
                      if (elegida != null) setState(() => _fecha = elegida);
                    },
                  ),
                  const SizedBox(height: Spacing.sm),
                  AppTextField(
                    controlador: _motivo,
                    etiqueta: 'Motivo (opcional)',
                    capitalizacion: TextCapitalization.sentences,
                    lineas: 2,
                  ),
                  const SizedBox(height: Spacing.lg),
                  AppTextField(
                    controlador: _responsable,
                    etiqueta: 'Responsable',
                    capitalizacion: TextCapitalization.words,
                  ),
                  const SizedBox(height: Spacing.xl),
                  AppButton(
                    texto: 'Registrar',
                    cargando: enviando,
                    onPressed: enviando ? null : _registrar,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
