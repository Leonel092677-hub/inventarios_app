import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_inventarios/data/api/api_cliente.dart';
import 'package:app_inventarios/data/models/usuario.dart';

/// Adaptador falso, igual que en repositorio_api_test: responde lo que
/// responde api-inventarios, sin red.
class _AdaptadorFalso implements HttpClientAdapter {
  _AdaptadorFalso(this.respuestas);

  final Map<String, (int, Object)> respuestas;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final clave = '${options.method} ${options.path}';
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

void main() {
  test('un rol desconocido se trata como BODEGUERO, no como ADMIN', () {
    expect(RolUsuario.desdeApi('ADMIN'), RolUsuario.admin);
    expect(RolUsuario.desdeApi('BODEGUERO'), RolUsuario.bodeguero);
    // Si mañana la API agrega un rol, la aplicacion no abre de mas.
    expect(RolUsuario.desdeApi('SUPERVISOR'), RolUsuario.bodeguero);
    expect(RolUsuario.desdeApi(null), RolUsuario.bodeguero);
  });

  test('el login guarda el usuario y su rol', () async {
    final cliente = _clienteCon(_AdaptadorFalso({
      'POST /auth/login': (
        200,
        {
          'accessToken': 'un-token',
          'usuario': {
            'id': 1,
            'email': 'ana@inventarios.com',
            'nombre': 'Ana Perez',
            'rol': 'ADMIN',
          },
        },
      ),
    }));

    await cliente.login('ana@inventarios.com', 'clave-de-prueba-larga');

    expect(cliente.usuario?.nombre, 'Ana Perez');
    expect(cliente.usuario?.rol, RolUsuario.admin);
    expect(cliente.usuario?.puedeEditarCatalogo, isTrue);
  });

  test('el BODEGUERO no puede editar el catalogo', () async {
    final cliente = _clienteCon(_AdaptadorFalso({
      'POST /auth/login': (
        200,
        {
          'accessToken': 'un-token',
          'usuario': {
            'id': 2,
            'email': 'luis@inventarios.com',
            'nombre': 'Luis Mora',
            'rol': 'BODEGUERO',
          },
        },
      ),
    }));

    await cliente.login('luis@inventarios.com', 'clave-de-prueba-larga');

    expect(cliente.usuario?.rol, RolUsuario.bodeguero);
    expect(cliente.usuario?.puedeEditarCatalogo, isFalse);
  });

  test('cerrar sesion borra el token y el usuario', () async {
    final cliente = _clienteCon(_AdaptadorFalso({
      'POST /auth/login': (
        200,
        {
          'accessToken': 'un-token',
          'usuario': {
            'id': 1,
            'email': 'ana@inventarios.com',
            'nombre': 'Ana Perez',
            'rol': 'ADMIN',
          },
        },
      ),
    }));

    await cliente.login('ana@inventarios.com', 'clave-de-prueba-larga');
    expect(cliente.haySesion, isTrue);

    cliente.cerrarSesion();

    expect(cliente.haySesion, isFalse);
    expect(cliente.usuario, isNull);
  });

  test('el registro manda nombre, correo y clave a /auth/registro', () async {
    final adaptador = _AdaptadorFalso({
      'POST /auth/registro': (
        201,
        {
          'id': 3,
          'email': 'nuevo@inventarios.com',
          'nombre': 'Nuevo Usuario',
          'rol': 'BODEGUERO',
        },
      ),
    });

    final cliente = _clienteCon(adaptador);

    // Si la ruta no coincidiera, el adaptador responderia 404 y esto
    // lanzaria ApiError.
    await cliente.registro(
      'Nuevo Usuario',
      'nuevo@inventarios.com',
      'clave-de-prueba-larga',
    );
  });

  test('un 409 se reconoce como conflicto de negocio', () {
    const error = ApiError('No se puede eliminar: tiene productos',
        codigo: 409);

    expect(error.esConflicto, isTrue);
    expect(error.esSesionVencida, isFalse);
    expect(error.mensaje, contains('tiene productos'));
  });
}
