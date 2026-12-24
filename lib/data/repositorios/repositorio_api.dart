import 'dart:async';

import '../api/api_cliente.dart';
import '../models/categoria.dart';
import '../models/enums.dart';
import '../models/movimiento.dart';
import '../models/pagina.dart';
import '../models/producto.dart';
import 'inventario_repository.dart';

/// Implementación que habla con api-inventarios (NestJS + Prisma).
///
/// La interfaz entrega streams porque la interfaz se diseñó para una base
/// que empuja cambios. Una API REST no empuja nada, así que aquí los
/// streams se alimentan de un refresco: cada escritura vuelve a pedir lo
/// que cambió y emite la lista nueva. La aplicación no nota la diferencia.
class RepositorioApi implements InventarioRepository {
  RepositorioApi(this._api);

  final ApiCliente _api;

  final _categorias = StreamController<List<Categoria>>.broadcast();
  final _productos = StreamController<List<Producto>>.broadcast();
  final _movimientos = StreamController<List<Movimiento>>.broadcast();

  List<Categoria> _ultimasCategorias = const [];
  List<Producto> _ultimosProductos = const [];
  List<Movimiento> _ultimosMovimientos = const [];

  /// El `meta` de la última lectura del catálogo: cuántos productos dice
  /// la API que hay y en cuántas páginas vinieron.
  MetaPagina metaProductos = MetaPagina.vacia;

  /// Lo que pide el boton Reintentar: volver a traerlo todo.
  @override
  Future<void> recargar() => cargar();

  /// Primera carga, después de iniciar sesión.
  Future<void> cargar() async {
    await Future.wait([
      _refrescarCategorias(),
      _refrescarProductos(),
      _refrescarMovimientos(),
    ]);
  }

  @override
  Stream<List<Categoria>> categorias() async* {
    yield _ultimasCategorias;
    yield* _categorias.stream;
  }

  @override
  Stream<List<Producto>> productos() async* {
    yield _ultimosProductos;
    yield* _productos.stream;
  }

  @override
  Stream<List<Movimiento>> movimientos() async* {
    yield _ultimosMovimientos;
    yield* _movimientos.stream;
  }

  @override
  Stream<List<Movimiento>> movimientosDe(String productoId) =>
      movimientos().map(
        (lista) => lista.where((m) => m.productoId == productoId).toList(),
      );

  @override
  Future<void> guardarCategoria(Categoria categoria) async {
    final cuerpo = <String, dynamic>{
      'nombre': categoria.nombre,
      if (categoria.descripcion != null) 'descripcion': categoria.descripcion,
    };

    if (categoria.id.isEmpty) {
      await _api.crear('/categorias', cuerpo);
    } else {
      await _api.actualizar('/categorias/${categoria.id}', cuerpo);
    }

    await _refrescarCategorias();
  }

  @override
  Future<void> eliminarCategoria(String id) async {
    // Si la categoría todavía tiene productos, la API responde 409 y ese
    // mensaje llega tal cual a la pantalla.
    await _api.eliminar('/categorias/$id');
    await _refrescarCategorias();
  }

  @override
  Future<void> guardarProducto(Producto producto) async {
    final cuerpo = <String, dynamic>{
      'codigo': producto.codigo,
      'nombre': producto.nombre,
      'precio': producto.costo,
      'stockMinimo': producto.minimo,
      'unidad': producto.unidad,
      'ubicacion': producto.ubicacion,
      'descripcion': producto.descripcion,
      'categoriaId': int.tryParse(producto.categoriaId) ?? 0,
    }..removeWhere((_, v) => v == null);

    if (producto.id.isEmpty) {
      await _api.crear('/productos', cuerpo);
    } else {
      // El código no se cambia: es la identidad del producto en bodega.
      await _api.actualizar('/productos/${producto.id}', cuerpo..remove('codigo'));
    }

    await _refrescarProductos();
  }

  @override
  Future<void> eliminarProducto(String id) async {
    await _api.eliminar('/productos/$id');
    await _refrescarProductos();
  }

  @override
  Future<void> registrarMovimiento(Movimiento movimiento) async {
    // La transacción vive en la API: una sola petición escribe el
    // movimiento y mueve el stock. Si no alcanza, responde 409 y no
    // cambia nada, y ese mensaje es el que ve el usuario.
    await _api.crear('/movimientos', {
      'productoId': int.tryParse(movimiento.productoId) ?? 0,
      'tipo': movimiento.tipo.api,
      'cantidad': movimiento.cantidad,
      if (movimiento.motivo.isNotEmpty) 'motivo': movimiento.motivo,
    });

    // El stock del producto cambió, así que se refrescan los dos.
    await Future.wait([_refrescarMovimientos(), _refrescarProductos()]);
  }

  /// Lo que se le pide a la API por vez. No es una garantía: la API
  /// tiene su propio tope y lo dice en el `meta`.
  static const _porPagina = 50;

  /// Recorre las páginas de una lista siguiendo el `meta` que devuelve la
  /// API, en vez de pedir un número grande y cruzar los dedos. Antes esto
  /// era `limit: 100`: con el producto 101 la aplicación habría empezado
  /// a mentir sin avisar.
  Future<Pagina<Map<String, dynamic>>> _todasLasPaginas(String ruta) async {
    final filas = <Map<String, dynamic>>[];
    var numero = 1;
    var meta = MetaPagina.vacia;

    while (true) {
      final pagina = await _api.paginar(
        ruta,
        consulta: {'page': numero, 'limit': _porPagina},
      );

      filas.addAll(pagina.elementos);
      meta = pagina.meta;

      // El tope de 200 vueltas es un seguro: si el `meta` viniera mal,
      // esto se detiene en vez de pedir páginas para siempre.
      if (pagina.elementos.isEmpty || numero >= meta.paginas || numero >= 200) {
        break;
      }
      numero++;
    }

    return Pagina(elementos: filas, meta: meta);
  }

  Future<void> _refrescarCategorias() async {
    final filas = (await _todasLasPaginas('/categorias')).elementos;
    _ultimasCategorias = filas
        .map((f) => Categoria(
              id: '${f['id']}',
              nombre: f['nombre'] as String? ?? '',
              descripcion: f['descripcion'] as String?,
            ))
        .toList();
    _categorias.add(_ultimasCategorias);
  }

  Future<void> _refrescarProductos() async {
    final pagina = await _todasLasPaginas('/productos');
    _ultimosProductos = pagina.elementos.map(_aProducto).toList();
    metaProductos = pagina.meta;
    _productos.add(_ultimosProductos);
  }

  Future<void> _refrescarMovimientos() async {
    final filas = (await _todasLasPaginas('/movimientos')).elementos;
    _ultimosMovimientos = filas.map(_aMovimiento).toList();
    _movimientos.add(_ultimosMovimientos);
  }

  Producto _aProducto(Map<String, dynamic> f) {
    final categoria = f['categoria'] as Map<String, dynamic>?;
    return Producto(
      id: '${f['id']}',
      codigo: f['codigo'] as String? ?? '',
      nombre: f['nombre'] as String? ?? '',
      categoriaId: '${categoria?['id'] ?? f['categoriaId'] ?? ''}',
      categoriaNombre: categoria?['nombre'] as String? ?? '',
      unidad: f['unidad'] as String? ?? 'u',
      // La API manda Decimal como texto para no perder centavos.
      costo: double.tryParse('${f['precio']}') ?? 0,
      stock: (f['stock'] as num?)?.toInt() ?? 0,
      minimo: (f['stockMinimo'] as num?)?.toInt() ?? 0,
      ubicacion: f['ubicacion'] as String?,
      descripcion: f['descripcion'] as String?,
    );
  }

  Movimiento _aMovimiento(Map<String, dynamic> f) {
    final producto = f['producto'] as Map<String, dynamic>?;
    return Movimiento(
      id: '${f['id']}',
      productoId: '${producto?['id'] ?? f['productoId'] ?? ''}',
      productoNombre: producto?['nombre'] as String? ?? '',
      tipo: TipoMovimiento.desde(f['tipo'] as String?),
      cantidad: (f['cantidad'] as num?)?.toInt() ?? 0,
      fecha: DateTime.tryParse(f['fecha'] as String? ?? '') ?? DateTime.now(),
      motivo: f['motivo'] as String? ?? '',
    );
  }

  void cerrar() {
    _categorias.close();
    _productos.close();
    _movimientos.close();
  }
}
