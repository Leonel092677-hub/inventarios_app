import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_inventarios/data/api/api_cliente.dart';
import 'package:app_inventarios/data/models/pagina.dart';
import 'package:app_inventarios/data/repositorios/repositorio_api.dart';

/// La rúbrica pide dos cosas: que los modelos lean `{ data, meta }` y que
/// la lista no se quede con una página. Antes el repositorio pedía
/// `limit: 100` y se conformaba: con 101 productos habría mostrado 100 y
/// no habría avisado de nada.

/// Responde por página, como la API de verdad.
class _ApiPaginada implements HttpClientAdapter {
  _ApiPaginada({required this.totalProductos, required this.tope});

  final int totalProductos;

  /// Lo que la API acepta como tamaño máximo de página.
  final int tope;

  final List<int> paginasPedidas = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final ruta = options.path;
    final pagina =
        int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
    final pedido =
        int.tryParse('${options.queryParameters['limit'] ?? tope}') ?? tope;
    final limite = pedido > tope ? tope : pedido;

    if (ruta != '/productos') {
      return _json({
        'data': <dynamic>[],
        'meta': {'total': 0, 'page': 1, 'limit': limite, 'totalPages': 1},
      });
    }

    paginasPedidas.add(pagina);

    final desde = (pagina - 1) * limite;
    final hasta = (desde + limite).clamp(0, totalProductos);
    final filas = [
      for (var i = desde; i < hasta; i++)
        {
          'id': i + 1,
          'codigo': 'P-${i + 1}',
          'nombre': 'Producto ${i + 1}',
          'precio': '1.00',
          'stock': 5,
          'stockMinimo': 1,
          'unidad': 'u',
          'activo': true,
          'categoria': {'id': 1, 'nombre': 'Herramientas'},
        },
    ];

    return _json({
      'data': filas,
      'meta': {
        'total': totalProductos,
        'page': pagina,
        'limit': limite,
        'totalPages': (totalProductos / limite).ceil(),
      },
    });
  }

  ResponseBody _json(Object cuerpo) => ResponseBody.fromString(
        jsonEncode(cuerpo),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

ApiCliente _cliente(_ApiPaginada adaptador) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = adaptador;
  return ApiCliente(baseUrl: 'http://localhost:3000', dio: dio);
}

void main() {
  group('el meta de la API', () {
    test('se lee tal cual cuando viene completo', () {
      final meta = MetaPagina.desdeApi(
        {'total': 137, 'page': 2, 'limit': 50, 'totalPages': 3},
        filas: 50,
      );

      expect(meta.total, 137);
      expect(meta.pagina, 2);
      expect(meta.limite, 50);
      expect(meta.paginas, 3);
      expect(meta.hayMas, isTrue);
    });

    test('en la ultima pagina no quedan mas', () {
      final meta = MetaPagina.desdeApi(
        {'total': 137, 'page': 3, 'limit': 50, 'totalPages': 3},
        filas: 37,
      );

      expect(meta.hayMas, isFalse);
    });

    test('si no viniera, se deduce de lo que llego y no revienta', () {
      final meta = MetaPagina.desdeApi(null, filas: 7);

      expect(meta.total, 7);
      expect(meta.pagina, 1);
      expect(meta.paginas, 1);
      expect(meta.hayMas, isFalse);
    });
  });

  group('el cliente devuelve las dos partes', () {
    test('paginar trae los datos y el meta', () async {
      final adaptador = _ApiPaginada(totalProductos: 120, tope: 50);
      final pagina = await _cliente(adaptador).paginar(
        '/productos',
        consulta: {'page': 1, 'limit': 50},
      );

      expect(pagina.elementos, hasLength(50));
      expect(pagina.meta.total, 120);
      expect(pagina.meta.paginas, 3);
      expect(pagina.meta.hayMas, isTrue);
    });
  });

  group('el repositorio recorre las paginas', () {
    test('con 120 productos los trae todos, no los primeros 100', () async {
      final adaptador = _ApiPaginada(totalProductos: 120, tope: 50);
      final repo = RepositorioApi(_cliente(adaptador));

      final productos = repo.productos();
      await repo.cargar();

      expect(adaptador.paginasPedidas, [1, 2, 3]);
      expect(repo.metaProductos.total, 120);
      expect(await productos.first, hasLength(120));
    });

    test('con una sola pagina no pide una segunda', () async {
      final adaptador = _ApiPaginada(totalProductos: 6, tope: 50);
      final repo = RepositorioApi(_cliente(adaptador));

      await repo.cargar();

      expect(adaptador.paginasPedidas, [1]);
      expect(repo.metaProductos.total, 6);
    });

    test('respeta el tope de la API aunque pida mas', () async {
      // La API corta en 20 por pagina aunque se le pidan 50.
      final adaptador = _ApiPaginada(totalProductos: 45, tope: 20);
      final repo = RepositorioApi(_cliente(adaptador));

      final productos = repo.productos();
      await repo.cargar();

      expect(adaptador.paginasPedidas, [1, 2, 3]);
      expect(await productos.first, hasLength(45));
    });
  });
}
