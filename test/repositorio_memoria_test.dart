import 'package:app_inventarios/data/models/enums.dart';
import 'package:app_inventarios/data/models/movimiento.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:flutter_test/flutter_test.dart';

/// La regla que protege el inventario: el movimiento y el stock de la
/// cabecera se escriben juntos, y una salida nunca deja el stock negativo.
void main() {
  late RepositorioMemoria repo;

  setUp(() => repo = RepositorioMemoria());
  tearDown(() => repo.dispose());

  Movimiento mov(String productoId, TipoMovimiento tipo, int cantidad) =>
      Movimiento(
        id: '',
        productoId: productoId,
        productoNombre: '',
        tipo: tipo,
        cantidad: cantidad,
        fecha: DateTime(2026, 12, 10),
        motivo: 'Prueba automatizada',
      );

  test('una entrada suma al stock de la cabecera', () async {
    await repo.registrarMovimiento(mov('pr-1', TipoMovimiento.entrada, 5));

    final producto =
        (await repo.productos().first).firstWhere((p) => p.id == 'pr-1');
    expect(producto.stock, 17); // arrancaba en 12
  });

  test('una salida resta al stock de la cabecera', () async {
    await repo.registrarMovimiento(mov('pr-1', TipoMovimiento.salida, 2));

    final producto =
        (await repo.productos().first).firstWhere((p) => p.id == 'pr-1');
    expect(producto.stock, 10);
  });

  test('una salida mayor que el stock se rechaza', () async {
    await expectLater(
      repo.registrarMovimiento(mov('pr-2', TipoMovimiento.salida, 99)),
      throwsA(isA<StateError>()),
    );
  });

  test('la operacion rechazada no deja rastro', () async {
    final antes =
        (await repo.productos().first).firstWhere((p) => p.id == 'pr-2');
    final movimientosAntes = (await repo.movimientos().first).length;

    await expectLater(
      repo.registrarMovimiento(mov('pr-2', TipoMovimiento.salida, 99)),
      throwsA(isA<StateError>()),
    );

    final despues =
        (await repo.productos().first).firstWhere((p) => p.id == 'pr-2');
    expect(despues.stock, antes.stock);
    expect((await repo.movimientos().first).length, movimientosAntes);
  });

  test('el estado se deriva del stock y del minimo', () async {
    final productos = await repo.productos().first;

    expect(productos.firstWhere((p) => p.id == 'pr-1').estado,
        EstadoStock.disponible);
    expect(productos.firstWhere((p) => p.id == 'pr-2').estado,
        EstadoStock.bajo);
    expect(productos.firstWhere((p) => p.id == 'pr-3').estado,
        EstadoStock.agotado);
  });

  test('no se elimina un producto con existencias', () async {
    await expectLater(
      repo.eliminarProducto('pr-1'),
      throwsA(isA<StateError>()),
    );
  });

  test('la cantidad debe ser mayor que cero', () async {
    await expectLater(
      repo.registrarMovimiento(mov('pr-1', TipoMovimiento.entrada, 0)),
      throwsA(isA<StateError>()),
    );
  });
}
