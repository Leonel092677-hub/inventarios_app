import 'package:flutter_test/flutter_test.dart';

import 'package:app_inventarios/data/models/categoria.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:app_inventarios/estado/categorias_provider.dart';

void main() {
  test('crear una categoria la agrega a la lista', () async {
    final repo = RepositorioMemoria();
    final antes = await repo.categorias().first;

    await repo.guardarCategoria(const Categoria(id: '', nombre: 'Pinturas'));

    final despues = await repo.categorias().first;
    expect(despues.length, antes.length + 1);
    expect(despues.map((c) => c.nombre), contains('Pinturas'));
  });

  test('editar una categoria cambia su nombre sin crear otra', () async {
    final repo = RepositorioMemoria();
    final antes = await repo.categorias().first;
    final primera = antes.first;

    await repo.guardarCategoria(
      Categoria(id: primera.id, nombre: 'Nombre corregido'),
    );

    final despues = await repo.categorias().first;
    expect(despues.length, antes.length);
    expect(despues.firstWhere((c) => c.id == primera.id).nombre,
        'Nombre corregido');
  });

  test('no se elimina una categoria que tiene productos', () async {
    final repo = RepositorioMemoria();
    final productos = await repo.productos().first;
    final conProductos = productos.first.categoriaId;

    await expectLater(
      repo.eliminarCategoria(conProductos),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'mensaje',
          contains('tiene productos'),
        ),
      ),
    );

    final despues = await repo.categorias().first;
    expect(despues.map((c) => c.id), contains(conProductos));
  });

  test('una categoria vacia si se elimina', () async {
    final repo = RepositorioMemoria();
    await repo.guardarCategoria(const Categoria(id: '', nombre: 'Vacia'));

    final creada =
        (await repo.categorias().first).firstWhere((c) => c.nombre == 'Vacia');
    await repo.eliminarCategoria(creada.id);

    final despues = await repo.categorias().first;
    expect(despues.map((c) => c.nombre), isNot(contains('Vacia')));
  });

  test('el provider devuelve el mensaje en vez de lanzar', () async {
    final repo = RepositorioMemoria();
    final provider = CategoriasProvider(repo);
    // Deja que el stream entregue la primera lista.
    await Future<void>.delayed(Duration.zero);

    final productos = await repo.productos().first;
    final error = await provider.eliminar(productos.first.categoriaId);

    expect(error, contains('tiene productos'));

    provider.dispose();
  });

  test('la busqueda del provider ignora tildes y mayusculas', () async {
    final repo = RepositorioMemoria();
    final provider = CategoriasProvider(repo);
    await Future<void>.delayed(Duration.zero);

    await provider.guardar(const Categoria(id: '', nombre: 'Eléctricos'));
    await Future<void>.delayed(Duration.zero);

    provider.buscar('electric');

    expect(provider.visibles.map((c) => c.nombre), contains('Eléctricos'));

    provider.dispose();
  });
}
