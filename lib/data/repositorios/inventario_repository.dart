import '../models/categoria.dart';
import '../models/movimiento.dart';
import '../models/producto.dart';

/// La frontera entre la aplicación y el almacén de datos.
/// Está escrita en el vocabulario del negocio, no en el de la base:
/// no hay «actualizar documento», hay «registrar movimiento».
abstract interface class InventarioRepository {
  Stream<List<Categoria>> categorias();
  Stream<List<Producto>> productos();
  Stream<List<Movimiento>> movimientos();
  Stream<List<Movimiento>> movimientosDe(String productoId);

  Future<void> guardarProducto(Producto producto);
  Future<void> eliminarProducto(String id);

  /// Escribe el movimiento Y ajusta el stock del producto en una sola
  /// operación. Si una de las dos partes falla, no se guarda ninguna.
  Future<void> registrarMovimiento(Movimiento movimiento);
}
