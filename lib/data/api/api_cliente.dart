import 'dart:async';

import 'package:dio/dio.dart';

import '../models/pagina.dart';
import '../models/usuario.dart';
import 'almacen_sesion.dart';

/// Error que la aplicación entiende: trae el mensaje que escribió la API,
/// no el texto técnico de Dio. La pantalla lo muestra tal cual.
class ApiError implements Exception {
  const ApiError(this.mensaje, {this.codigo});

  final String mensaje;
  final int? codigo;

  bool get esSesionVencida => codigo == 401;

  /// 409: la API rechazó la operación por una regla de negocio (stock
  /// insuficiente, categoría con productos, código repetido). El diseño
  /// del examen pide que estos se vean como un mensaje claro.
  bool get esConflicto => codigo == 409;

  /// 403: el rol no alcanza. No debería ocurrir si la interfaz oculta
  /// bien los botones, pero si ocurre conviene decirlo sin tecnicismos.
  bool get esSinPermiso => codigo == 403;

  @override
  String toString() => mensaje;
}

/// Habla con api-inventarios (NestJS + Prisma). Guarda el token del login
/// en el almacén cifrado del sistema y lo pone en cada petición; si la API
/// responde 401 lo borra, y la sesión se restaura sola al volver a abrir.
class ApiCliente {
  ApiCliente({required String baseUrl, Dio? dio, AlmacenSesion? almacen})
      : this._(baseUrl, dio, almacen);

  ApiCliente._(String baseUrl, Dio? dio, this._almacen)
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                // Render duerme el plan gratuito: la primera petición
                // después de un rato puede tardar casi un minuto.
                connectTimeout: const Duration(seconds: 60),
                receiveTimeout: const Duration(seconds: 60),
                headers: {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (opciones, siguiente) {
          final t = _token;
          if (t != null) opciones.headers['Authorization'] = 'Bearer $t';
          siguiente.next(opciones);
        },
        onError: (error, siguiente) {
          if (error.response?.statusCode == 401) {
            _token = null;
            _usuario = null;
            unawaited(_almacen?.borrar() ?? Future<void>.value());
            // Avisa a la aplicacion para que el router mande al login.
            onSesionVencida?.call();
          }
          siguiente.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final AlmacenSesion? _almacen;
  String? _token;
  Usuario? _usuario;

  /// Lo llama el cliente cuando la API responde 401 y el token se tira.
  /// SesionProvider se engancha aqui para avisar al router.
  void Function()? onSesionVencida;

  bool get haySesion => _token != null;

  /// Quién tiene la sesión abierta. La aplicación lo usa para decidir qué
  /// botones muestra; la API vuelve a comprobar el rol en cada petición,
  /// así que ocultar un botón es comodidad, no seguridad.
  Usuario? get usuario => _usuario;

  Future<void> login(String correo, String clave) async {
    final datos = await _pedir<Map<String, dynamic>>(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {'email': correo, 'password': clave},
      ),
    );
    _token = datos['accessToken'] as String?;
    if (_token == null) {
      throw const ApiError('La API no devolvió un token de acceso.');
    }

    final u = datos['usuario'];
    if (u is Map<String, dynamic>) _usuario = Usuario.desdeApi(u);

    // El token va al almacen cifrado: asi la sesion sigue abierta la
    // proxima vez que se abra la aplicacion.
    await _almacen?.guardar(_token!, _usuario);
  }

  /// Vuelve a levantar la sesion que quedo guardada. Devuelve false si no
  /// habia ninguna. No pregunta a la API: si el token ya vencio, la
  /// primera peticion devolvera 401 y entonces se borra.
  Future<bool> restaurar() async {
    final guardada = await _almacen?.leer();
    if (guardada == null) return false;
    _token = guardada.token;
    _usuario = guardada.usuario;
    return true;
  }

  /// Alta de usuario. La API ignora cualquier rol que se le mande: toda
  /// cuenta nueva nace como BODEGUERO.
  Future<void> registro(String nombre, String correo, String clave) async {
    await _pedir<Map<String, dynamic>>(
      () => _dio.post<Map<String, dynamic>>(
        '/auth/registro',
        data: {'nombre': nombre, 'email': correo, 'password': clave},
      ),
    );
  }

  Future<void> cerrarSesion() async {
    _token = null;
    _usuario = null;
    await _almacen?.borrar();
  }

  /// Todas las listas de la API vienen como { data, meta }. Esto
  /// devuelve las dos partes: el `meta` es lo que dice cuantas paginas
  /// faltan por pedir.
  Future<Pagina<Map<String, dynamic>>> paginar(
    String ruta, {
    Map<String, dynamic>? consulta,
  }) async {
    final cuerpo = await _pedir<Map<String, dynamic>>(
      () => _dio.get<Map<String, dynamic>>(ruta, queryParameters: consulta),
    );

    final filas = (cuerpo['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    return Pagina(
      elementos: filas,
      meta: MetaPagina.desdeApi(
        cuerpo['meta'] as Map<String, dynamic>?,
        filas: filas.length,
      ),
    );
  }

  /// Cuando solo interesan los datos de una pagina suelta.
  Future<List<Map<String, dynamic>>> listar(
    String ruta, {
    Map<String, dynamic>? consulta,
  }) async =>
      (await paginar(ruta, consulta: consulta)).elementos;

  Future<Map<String, dynamic>> crear(
    String ruta,
    Map<String, dynamic> cuerpo,
  ) =>
      _pedir<Map<String, dynamic>>(
        () => _dio.post<Map<String, dynamic>>(ruta, data: cuerpo),
      );

  Future<Map<String, dynamic>> actualizar(
    String ruta,
    Map<String, dynamic> cuerpo,
  ) =>
      _pedir<Map<String, dynamic>>(
        () => _dio.patch<Map<String, dynamic>>(ruta, data: cuerpo),
      );

  Future<void> eliminar(String ruta) async {
    await _pedir<dynamic>(() => _dio.delete<dynamic>(ruta));
  }

  /// Un único sitio donde se traduce un fallo de red o un código HTTP a
  /// un ApiError con el mensaje de la API.
  Future<T> _pedir<T>(Future<Response<T>> Function() peticion) async {
    try {
      final respuesta = await peticion();
      return respuesta.data as T;
    } on DioException catch (e) {
      final codigo = e.response?.statusCode;
      final cuerpo = e.response?.data;

      if (cuerpo is Map && cuerpo['message'] != null) {
        final mensaje = cuerpo['message'];
        // En un 400 de validación, message es una lista de motivos.
        throw ApiError(
          mensaje is List ? mensaje.join('\n') : mensaje.toString(),
          codigo: codigo,
        );
      }

      if (codigo == null) {
        throw const ApiError(
          'No se pudo contactar con el servidor. Revisa tu conexión.',
        );
      }

      throw ApiError('La API respondió $codigo.', codigo: codigo);
    }
  }
}
