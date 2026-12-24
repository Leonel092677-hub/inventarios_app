import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/utils/texto.dart';
import '../data/api/api_cliente.dart';
import '../data/models/categoria.dart';
import '../data/repositorios/inventario_repository.dart';

/// Las categorías son la tabla maestra del catálogo: el formulario de
/// producto las necesita, y la pantalla de Categorías las administra.
class CategoriasProvider extends ChangeNotifier {
  CategoriasProvider(this._repo) {
    _sub = _repo.categorias().listen(
      (datos) {
        _lista = datos;
        _error = null;
        _cargando = false;
        notifyListeners();
      },
      onError: (_) {
        _error = 'No pudimos cargar las categorías.';
        _cargando = false;
        notifyListeners();
      },
    );
  }

  final InventarioRepository _repo;
  StreamSubscription<List<Categoria>>? _sub;

  List<Categoria> _lista = const [];
  bool _cargando = true;
  String? _error;
  String _busqueda = '';

  bool get cargando => _cargando;
  String? get error => _error;
  String get busqueda => _busqueda;
  List<Categoria> get todas => _lista;

  List<Categoria> get visibles {
    final q = _busqueda.trim();
    if (q.isEmpty) return _lista;
    return _lista.where((c) => contiene(c.nombre, q)).toList();
  }

  Categoria? porId(String id) {
    for (final c in _lista) {
      if (c.id == id) return c;
    }
    return null;
  }

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  Future<String?> guardar(Categoria categoria) =>
      _intentar(() => _repo.guardarCategoria(categoria),
          'No pudimos guardar la categoría.');

  Future<String?> eliminar(String id) => _intentar(
      () => _repo.eliminarCategoria(id), 'No pudimos eliminar la categoría.');

  /// Devuelve null si salió bien, y si no el mensaje que debe leer el
  /// usuario. Un 409 de la API —por ejemplo, una categoría que todavía
  /// tiene productos— se muestra con el texto que escribió la API.
  Future<String?> _intentar(
    Future<void> Function() accion,
    String siFalla,
  ) async {
    try {
      await accion();
      return null;
    } on ApiError catch (e) {
      return e.mensaje;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return siFalla;
    }
  }

  /// La vuelve a pedir el boton Reintentar del estado de error.
  Future<void> recargar() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.recargar();
    } catch (_) {
      _error = 'No pudimos cargar las categorías.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
