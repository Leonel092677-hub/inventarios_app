import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/utils/texto.dart';
import '../data/api/api_cliente.dart';
import '../data/models/enums.dart';
import '../data/models/producto.dart';
import '../data/repositorios/inventario_repository.dart';

/// FLUJO 2 - CABECERA. Solo productos.
class ProductosProvider extends ChangeNotifier {
  ProductosProvider(this._repo) {
    _sub = _repo.productos().listen(
      (datos) {
        _lista = datos;
        _error = null;
        _cargando = false;
        notifyListeners();
      },
      onError: (_) {
        _error = 'No pudimos cargar el inventario.';
        _cargando = false;
        notifyListeners();
      },
    );
  }

  final InventarioRepository _repo;
  StreamSubscription<List<Producto>>? _sub;

  List<Producto> _lista = const [];
  bool _cargando = true;
  String? _error;
  String _busqueda = '';
  EstadoStock? _filtro;
  String? _filtroCategoria;

  bool get cargando => _cargando;
  String? get error => _error;
  String get busqueda => _busqueda;
  EstadoStock? get filtro => _filtro;

  /// El diseno filtra la lista con fichas de categoria: null es «Todos».
  String? get filtroCategoria => _filtroCategoria;

  bool get hayFiltros =>
      _busqueda.trim().isNotEmpty || _filtro != null || _filtroCategoria != null;
  List<Producto> get todos => _lista;

  /// Lista ya filtrada. La comparación ignora tildes.
  List<Producto> get visibles {
    final q = _busqueda.trim();
    return _lista.where((p) {
      final deLaCategoria =
          _filtroCategoria == null || p.categoriaId == _filtroCategoria;
      final porEstado = _filtro == null || p.estado == _filtro;
      final porTexto = q.isEmpty ||
          contiene(p.nombre, q) ||
          contiene(p.codigo, q) ||
          contiene(p.ubicacion ?? '', q);
      return porEstado && deLaCategoria && porTexto;
    }).toList();
  }

  int get totalProductos => _lista.length;
  int get totalBajos =>
      _lista.where((p) => p.estado == EstadoStock.bajo).length;
  int get totalAgotados =>
      _lista.where((p) => p.estado == EstadoStock.agotado).length;
  double get valorInventario =>
      _lista.fold(0, (t, p) => t + p.valorInventario);

  Map<String, int> get porCategoria {
    final conteo = <String, int>{};
    for (final p in _lista) {
      conteo[p.categoriaNombre] = (conteo[p.categoriaNombre] ?? 0) + 1;
    }
    return conteo;
  }

  Map<String, int> get porEstado => {
        for (final e in EstadoStock.values)
          e.label: _lista.where((p) => p.estado == e).length,
      };

  Producto? porId(String id) {
    for (final p in _lista) {
      if (p.id == id) return p;
    }
    return null;
  }

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  /// La vuelve a pedir el botón «Reintentar» del estado de error.
  Future<void> recargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.recargar();
    } catch (_) {
      _error = 'No pudimos cargar el inventario.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void filtrar(EstadoStock? estado) {
    _filtro = _filtro == estado ? null : estado;
    notifyListeners();
  }

  /// null vuelve a «Todos».
  void filtrarCategoria(String? categoriaId) {
    _filtroCategoria = categoriaId;
    notifyListeners();
  }

  void limpiarFiltros() {
    _busqueda = '';
    _filtro = null;
    _filtroCategoria = null;
    notifyListeners();
  }

  Future<String?> guardar(Producto producto) async {
    try {
      await _repo.guardarProducto(producto);
      return null;
    } on ApiError catch (e) {
      // El mensaje del 409 de la API es el que debe leer el usuario.
      return e.mensaje;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'No pudimos guardar el producto.';
    }
  }

  Future<String?> eliminar(String id) async {
    try {
      await _repo.eliminarProducto(id);
      return null;
    } on ApiError catch (e) {
      // El mensaje del 409 de la API es el que debe leer el usuario.
      return e.mensaje;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'No pudimos eliminar el producto.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
