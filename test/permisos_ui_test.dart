import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_inventarios/app.dart';
import 'package:app_inventarios/data/api/api_cliente.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:app_inventarios/estado/sesion_provider.dart';

/// La regla del diseño del examen:
///
///   ADMIN: crea, edita y elimina categorías y productos; registra
///   movimientos. BODEGUERO: consulta todo y registra movimientos (no ve
///   botones de crear, editar ni eliminar).
///
/// Esta prueba entra con cada rol y mira qué botones quedan en pantalla.
class _AdaptadorLogin implements HttpClientAdapter {
  _AdaptadorLogin(this.rol);

  final String rol;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode({
        'accessToken': 'un-token',
        'usuario': {
          'id': 1,
          'email': 'quien@inventarios.com',
          'nombre': 'Quien Sea',
          'rol': rol,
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

/// Monta la aplicación con los datos en memoria, pero con una sesión real
/// contra una API falsa que devuelve el rol pedido.
Future<void> _entrarComo(WidgetTester tester, String rol) async {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'))
    ..httpClientAdapter = _AdaptadorLogin(rol);
  final api = ApiCliente(baseUrl: 'http://localhost:3000', dio: dio);

  await tester.pumpWidget(
    App(
      repositorio: RepositorioMemoria(),
      sesion: SesionProvider(api: api),
    ),
  );
  await tester.pumpAndSettle();

  await tester.enterText(
      find.byType(TextFormField).first, 'quien@inventarios.com');
  await tester.enterText(find.byType(TextFormField).last, 'clave-de-prueba');
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el ADMIN ve el boton de agregar producto', (tester) async {
    await _entrarComo(tester, 'ADMIN');

    expect(find.text('Agregar'), findsOneWidget);
  });

  testWidgets('el BODEGUERO NO ve el boton de agregar producto',
      (tester) async {
    await _entrarComo(tester, 'BODEGUERO');

    expect(find.text('Agregar'), findsNothing);
  });

  testWidgets('el ADMIN ve crear y editar categorias', (tester) async {
    await _entrarComo(tester, 'ADMIN');
    await tester.tap(find.text('Categorías').last);
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsWidgets);
    expect(find.byIcon(Icons.delete_outline), findsWidgets);
  });

  testWidgets('el BODEGUERO consulta categorias pero no las toca',
      (tester) async {
    await _entrarComo(tester, 'BODEGUERO');
    await tester.tap(find.text('Categorías').last);
    await tester.pumpAndSettle();

    // Ve la lista...
    expect(find.byType(ListTile), findsWidgets);
    // ...pero no los botones de crear, editar ni eliminar.
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
  });

  testWidgets('el BODEGUERO si puede registrar movimientos', (tester) async {
    await _entrarComo(tester, 'BODEGUERO');
    await tester.tap(find.text('Movimientos').last);
    await tester.pumpAndSettle();

    // El diseño lo dice: el BODEGUERO registra movimientos.
    expect(find.byType(FloatingActionButton), findsWidgets);
  });

  testWidgets('el perfil muestra el rol que devolvio la API', (tester) async {
    await _entrarComo(tester, 'BODEGUERO');
    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();

    expect(find.text('BODEGUERO'), findsOneWidget);
    expect(find.text('Quien Sea'), findsOneWidget);
  });
}
