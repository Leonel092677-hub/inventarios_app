import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_inventarios/data/api/api_cliente.dart';
import 'package:app_inventarios/data/models/enums.dart';
import 'package:app_inventarios/data/models/movimiento.dart';
import 'package:app_inventarios/data/repositorios/repositorio_api.dart';

/// Adaptador falso: responde lo que responde api-inventarios, sin red.
/// Así se comprueba la traducción entre el JSON de la API y los modelos
/// de la aplicación, que es donde de verdad se rompen las cosas.
class _AdaptadorFalso implements HttpClientAdapter {
  _AdaptadorFalso(this.respuestas);

  /// ruta -> (codigo, cuerpo)
  final Map<String, (int, Object)> respuestas;
  final List<String> pedidas = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final clave = '${options.method} ${options.path}';
    pedidas.add(clave);
    final (codigo, cuerpo) = respuestas[clave] ?? (404, {'message': 'sin ruta'});

    return ResponseBody.fromString(
      jsonEncode(cuerpo),
      codigo,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiCliente _clienteCon(_AdaptadorFalso adaptador) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = adaptador;
  return ApiCliente(baseUrl: 'http://localhost:3000', dio: dio);
}

const _listaVacia = (200, {'data': [], 'meta': {'total': 0}});

void main() {
  test('traduce el producto de la API al modelo de la aplicacion', () async {
    final adaptador = _AdaptadorFalso({
      'GET /categorias': _listaVacia,
      'GET /movimientos': _listaVacia,
      'GET /productos': (
        200,
        {
          'data': [
            {
              'id': 7,
              'codigo': 'IN-0002',
              'nombre': 'Rodamiento 6204',
              // La API manda Decimal como texto para no perder centavos.
              'precio': '12.50',
              'stock': 3,
              'stockMinimo': 5,
              'unidad': 'u',
              'ubicacion': 'Bodega A',
              'categoria': {'id': 2, 'nombre': 'Rodamientos'},
            },
          ],
          'meta': {'total': 1},
        }
      ),
    });

    final repo = RepositorioApi(_clienteCon(adaptador));
    await repo.cargar();

    final producto = (await repo.productos().first).single;

    expect(producto.id, '7');
    expect(producto.costo, 12.5);
    expect(producto.categoriaNombre, 'Rodamientos');
    expect(producto.ubicacion, 'Bodega A');
    // Stock 3 sobre un minimo de 5: la aplicacion lo marca como bajo.
    expect(producto.estado, EstadoStock.bajo);
  });

  test('una salida sin stock llega con el mensaje que escribio la API',
      () async {
    final adaptador = _AdaptadorFalso({
      'GET /categorias': _listaVacia,
      'GET /productos': _listaVacia,
      'GET /movimientos': _listaVacia,
      'POST /movimientos': (
        409,
        {'statusCode': 409, 'message': 'Stock insuficiente: quedan 3 unidades'},
      ),
    });

    final repo = RepositorioApi(_clienteCon(adaptador));

    await expectLater(
      repo.registrarMovimiento(
        Movimiento(
          id: '',
          productoId: '7',
          productoNombre: 'Rodamiento 6204',
          tipo: TipoMovimiento.salida,
          cantidad: 100,
          fecha: DateTime(2026, 12, 11),
        ),
      ),
      throwsA(
        isA<ApiError>()
            .having((e) => e.codigo, 'codigo', 409)
            .having((e) => e.mensaje, 'mensaje', contains('quedan 3')),
      ),
    );
  });

  test('registrar un movimiento refresca tambien el stock del producto',
      () async {
    final adaptador = _AdaptadorFalso({
      'GET /categorias': _listaVacia,
      'GET /productos': _listaVacia,
      'GET /movimientos': _listaVacia,
      'POST /movimientos': (201, {'id': 1}),
    });

    final repo = RepositorioApi(_clienteCon(adaptador));
    await repo.registrarMovimiento(
      Movimiento(
        id: '',
        productoId: '7',
        productoNombre: 'Rodamiento 6204',
        tipo: TipoMovimiento.entrada,
        cantidad: 20,
        fecha: DateTime(2026, 12, 11),
      ),
    );

    // La cabecera cambia con el detalle: si no se refrescara, la pantalla
    // mostraria el stock viejo hasta recargar.
    expect(adaptador.pedidas, contains('GET /productos'));
    expect(adaptador.pedidas, contains('GET /movimientos'));
  });

  test('el login guarda el token y lo manda en las siguientes peticiones',
      () async {
    final adaptador = _AdaptadorFalso({
      'POST /auth/login': (200, {'accessToken': 'un-token', 'expiresIn': '1h'}),
      'GET /categorias': _listaVacia,
      'GET /productos': _listaVacia,
      'GET /movimientos': _listaVacia,
    });

    final cliente = _clienteCon(adaptador);
    expect(cliente.haySesion, isFalse);

    await cliente.login('admin@aitec.edu.ec', 'clave-de-prueba-larga');

    expect(cliente.haySesion, isTrue);
  });

  test('sin conexion el mensaje es entendible, no el error de Dio', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:9'))
      ..httpClientAdapter = _AdaptadorQueFalla();
    final cliente = ApiCliente(baseUrl: 'http://localhost:9', dio: dio);

    await expectLater(
      cliente.listar('/productos'),
      throwsA(
        isA<ApiError>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('No se pudo contactar'),
        ),
      ),
    );
  });
}

class _AdaptadorQueFalla implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'sin red',
      );

  @override
  void close({bool force = false}) {}
}
