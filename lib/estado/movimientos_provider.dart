import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api/api_cliente.dart';
import '../data/models/enums.dart';
import '../data/models/movimiento.dart';
import '../data/repositorios/inventario_repository.dart';

/// FLUJO 3 - TRANSACCIONES. Solo movimientos de inventario.
class MovimientosProvider extends ChangeNotifier {
  MovimientosProvider(this._repo) {
    _sub = _repo.movimientos().listen(
      (datos) {
        _lista = datos;
        _error = null;
        _cargando = false;
        notifyListeners();
      },
      onError: (_) {
        _error = 'No pudimos cargar los movimientos.';
        _cargando = false;
        notifyListeners();
      },
    );
  }

  final InventarioRepository _repo;
  StreamSubscription<List<Movimiento>>? _sub;

  List<Movimiento> _lista = const [];
  bool _cargando = true;
  bool _enviando = false;
  String? _error;
  TipoMovimiento? _filtro;

  bool get cargando => _cargando;
  bool get enviando => _enviando;
  String? get error => _error;
  TipoMovimiento? get filtro => _filtro;

  List<Movimiento> get visibles {
    final lista = _filtro == null
        ? [..._lista]
        : _lista.where((m) => m.tipo == _filtro).toList();
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  List<Movimiento> de(String productoId) =>
      (_lista.where((m) => m.productoId == productoId).toList()
        ..sort((a, b) => b.fecha.compareTo(a.fecha)));

  int get total => _lista.length;
  int get unidadesEntrada => _lista
      .where((m) => m.tipo == TipoMovimiento.entrada)
      .fold(0, (t, m) => t + m.cantidad);
  int get unidadesSalida => _lista
      .where((m) => m.tipo == TipoMovimiento.salida)
      .fold(0, (t, m) => t + m.cantidad);

  Map<String, int> get porTipo => {
        for (final t in TipoMovimiento.values)
          t.label: _lista.where((m) => m.tipo == t).length,
      };

  void filtrar(TipoMovimiento? tipo) {
    _filtro = _filtro == tipo ? null : tipo;
    notifyListeners();
  }

  Future<String?> registrar(Movimiento movimiento) =>
      _ejecutar(() => _repo.registrarMovimiento(movimiento));

  Future<String?> _ejecutar(Future<void> Function() accion) async {
    if (_enviando) return 'Hay una operación en curso.';
    _enviando = true;
    notifyListeners();
    try {
      await accion();
      return null;
    } on ApiError catch (e) {
      // El mensaje del 409 de la API es el que debe leer el usuario.
      return e.mensaje;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'No pudimos guardar el movimiento. Inténtalo de nuevo.';
    } finally {
      _enviando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
