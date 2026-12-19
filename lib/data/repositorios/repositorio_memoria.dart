import 'dart:async';

import '../mock/mock_data.dart';
import '../models/categoria.dart';
import '../models/enums.dart';
import '../models/movimiento.dart';
import '../models/producto.dart';
import 'inventario_repository.dart';

/// Implementación en memoria. Reproduce exactamente la misma regla
/// transaccional que la versión de Firestore, para poder probarla sin red.
class RepositorioMemoria implements InventarioRepository {
  RepositorioMemoria() {
    _productos = [...productosDemo];
    _movimientos = [...movimientosDemo];
    _emitir();
  }

  late List<Producto> _productos;
  late List<Movimiento> _movimientos;
  var _secuencia = 100;

  final _ctrlProductos =
      StreamController<List<Producto>>.broadcast();
  final _ctrlMovimientos =
      StreamController<List<Movimiento>>.broadcast();

  void _emitir() {
    _ctrlProductos.add(List.unmodifiable(_productos));
    _ctrlMovimientos.add(List.unmodifiable(_movimientos));
  }

  @override
  Stream<List<Categoria>> categorias() => Stream.value(categoriasDemo);

  @override
  Stream<List<Producto>> productos() async* {
    yield List.unmodifiable(_productos);
    yield* _ctrlProductos.stream;
  }

  @override
  Stream<List<Movimiento>> movimientos() async* {
    yield List.unmodifiable(_movimientos);
    yield* _ctrlMovimientos.stream;
  }

  @override
  Stream<List<Movimiento>> movimientosDe(String productoId) =>
      movimientos().map(
        (lista) => lista.where((m) => m.productoId == productoId).toList()
          ..sort((a, b) => b.fecha.compareTo(a.fecha)),
      );

  @override
  Future<void> guardarProducto(Producto producto) async {
    final i = _productos.indexWhere((p) => p.id == producto.id);
    if (i >= 0) {
      // Al editar no se toca el stock: solo lo mueve un movimiento.
      _productos[i] = producto.copiar(stock: _productos[i].stock);
    } else {
      _secuencia++;
      _productos.add(Producto(
        id: 'pr-$_secuencia',
        codigo: producto.codigo,
        nombre: producto.nombre,
        categoriaId: producto.categoriaId,
        categoriaNombre: producto.categoriaNombre,
        unidad: producto.unidad,
        costo: producto.costo,
        stock: 0,
        minimo: producto.minimo,
        ubicacion: producto.ubicacion,
      ));
    }
    _emitir();
  }

  @override
  Future<void> eliminarProducto(String id) async {
    final producto = _productos.firstWhere(
      (p) => p.id == id,
      orElse: () => throw StateError('El producto ya no existe.'),
    );
    if (producto.stock > 0) {
      throw StateError('No se elimina un producto con existencias.');
    }
    _productos.removeWhere((p) => p.id == id);
    _movimientos.removeWhere((m) => m.productoId == id);
    _emitir();
  }

  @override
  Future<void> registrarMovimiento(Movimiento movimiento) async {
    final i = _productos.indexWhere((p) => p.id == movimiento.productoId);
    if (i < 0) throw StateError('El producto ya no existe.');
    if (movimiento.cantidad <= 0) {
      throw StateError('La cantidad debe ser mayor que cero.');
    }

    final producto = _productos[i];
    final nuevoStock = producto.stock + movimiento.delta;

    // La regla que protege la integridad: no se despacha lo que no hay.
    if (nuevoStock < 0) {
      throw StateError(
        'No hay existencias suficientes: quedan ${producto.stock} '
        '${producto.unidad}.',
      );
    }

    _secuencia++;
    // Las dos escrituras ocurren juntas, después de validar.
    _movimientos.add(Movimiento(
      id: 'mv-$_secuencia',
      productoId: producto.id,
      productoNombre: producto.nombre,
      tipo: movimiento.tipo,
      cantidad: movimiento.cantidad,
      fecha: movimiento.fecha,
      motivo: movimiento.motivo,
      responsable: movimiento.responsable,
    ));
    _productos[i] = producto.copiar(stock: nuevoStock);
    _emitir();
  }

  void dispose() {
    _ctrlProductos.close();
    _ctrlMovimientos.close();
  }
}

/// Reexportado para que las pruebas no tengan que importar los enumerados
/// por separado cuando solo construyen un movimiento.
typedef TipoDeMovimiento = TipoMovimiento;
