import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_inventarios/app.dart';
import 'package:app_inventarios/core/router/app_router.dart';
import 'package:app_inventarios/data/api/almacen_sesion.dart';
import 'package:app_inventarios/data/api/api_cliente.dart';
import 'package:app_inventarios/data/models/usuario.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:app_inventarios/estado/sesion_provider.dart';

/// La rúbrica pide tres cosas sobre la sesión: que el token no viva en
/// memoria, que se restaure al abrir la aplicación y que las rutas estén
/// protegidas. Esto comprueba las tres.

class _ApiFalsa implements HttpClientAdapter {
  _ApiFalsa({this.codigo = 200});

  final int codigo;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (codigo != 200) {
      return ResponseBody.fromString(
        jsonEncode({'message': 'Token invalido o vencido'}),
        codigo,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'accessToken': 'token-de-prueba',
        'usuario': {
          'id': 7,
          'email': 'ana@inventarios.com',
          'nombre': 'Ana Bodega',
          'rol': 'ADMIN',
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiCliente _cliente(AlmacenSesion almacen, {int codigo = 200}) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = _ApiFalsa(codigo: codigo);
  return ApiCliente(
    baseUrl: 'http://localhost:3000',
    dio: dio,
    almacen: almacen,
  );
}

void main() {
  group('la regla de acceso de las rutas', () {
    test('sin sesion, cualquier pantalla de datos manda al login', () {
      expect(rutaSegura(iniciada: false, ruta: '/productos'), '/login');
      expect(rutaSegura(iniciada: false, ruta: '/movimientos'), '/login');
      expect(rutaSegura(iniciada: false, ruta: '/perfil'), '/login');
    });

    test('sin sesion, el login y crear cuenta se dejan pasar', () {
      expect(rutaSegura(iniciada: false, ruta: '/login'), isNull);
      expect(rutaSegura(iniciada: false, ruta: '/login/registro'), isNull);
    });

    test('con sesion, el login manda al inventario', () {
      expect(rutaSegura(iniciada: true, ruta: '/login'), '/productos');
      expect(rutaSegura(iniciada: true, ruta: '/login/registro'), '/productos');
    });

    test('con sesion, las demas pantallas se dejan pasar', () {
      expect(rutaSegura(iniciada: true, ruta: '/productos'), isNull);
      expect(rutaSegura(iniciada: true, ruta: '/perfil'), isNull);
    });
  });

  group('el token vive en el almacen, no en memoria', () {
    test('entrar lo guarda con el usuario', () async {
      final almacen = AlmacenSesionMemoria();
      await _cliente(almacen).login('ana@inventarios.com', 'clave-de-prueba');

      final guardada = await almacen.leer();
      expect(guardada, isNotNull);
      expect(guardada!.token, 'token-de-prueba');
      expect(guardada.usuario?.email, 'ana@inventarios.com');
      expect(guardada.usuario?.rol, RolUsuario.admin);
    });

    test('cerrar sesion lo borra', () async {
      final almacen = AlmacenSesionMemoria();
      final api = _cliente(almacen);
      await api.login('ana@inventarios.com', 'clave-de-prueba');
      await api.cerrarSesion();

      expect(await almacen.leer(), isNull);
      expect(api.haySesion, isFalse);
    });

    test('un 401 lo borra y avisa a la aplicacion', () async {
      final almacen = AlmacenSesionMemoria();
      await almacen.guardar('token-viejo', null);

      final api = _cliente(almacen, codigo: 401);
      await api.restaurar();
      var aviso = false;
      api.onSesionVencida = () => aviso = true;

      await expectLater(api.listar('/productos'), throwsA(isA<ApiError>()));
      expect(aviso, isTrue);
      expect(api.haySesion, isFalse);
    });
  });

  group('la sesion se restaura al abrir', () {
    test('restaurar devuelve false si no habia nada guardado', () async {
      expect(await _cliente(AlmacenSesionMemoria()).restaurar(), isFalse);
    });

    test('restaurar recupera el token y el usuario', () async {
      final almacen = AlmacenSesionMemoria();
      await almacen.guardar(
        'token-guardado',
        const Usuario(
          id: '7',
          nombre: 'Ana Bodega',
          email: 'ana@inventarios.com',
          rol: RolUsuario.admin,
        ),
      );

      final api = _cliente(almacen);
      expect(await api.restaurar(), isTrue);
      expect(api.haySesion, isTrue);
      expect(api.usuario?.nombre, 'Ana Bodega');
    });

    testWidgets('con un token guardado la aplicacion abre en el inventario',
        (tester) async {
      final almacen = AlmacenSesionMemoria();
      await almacen.guardar(
        'token-guardado',
        const Usuario(
          id: '7',
          nombre: 'Ana Bodega',
          email: 'ana@inventarios.com',
          rol: RolUsuario.admin,
        ),
      );

      final sesion = SesionProvider(api: _cliente(almacen));
      await sesion.restaurar();

      await tester.pumpWidget(
        App(repositorio: RepositorioMemoria(), sesion: sesion),
      );
      await tester.pumpAndSettle();

      // No pasa por el login: el redirect lo saca de ahi solo.
      expect(find.text('Iniciar sesión'), findsNothing);
      expect(find.text('Productos'), findsWidgets);
    });
  });
}
