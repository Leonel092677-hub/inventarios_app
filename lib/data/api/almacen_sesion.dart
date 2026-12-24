import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/usuario.dart';

/// Lo que sobrevive a cerrar la aplicación: el token y quién lo pidió.
class SesionGuardada {
  const SesionGuardada({required this.token, this.usuario});

  final String token;
  final Usuario? usuario;
}

/// Dónde vive la sesión mientras la aplicación está cerrada.
///
/// Es una interfaz a propósito: las pruebas ponen un doble en memoria y no
/// tocan el llavero del sistema, y el modo demostración corre sin almacén.
abstract class AlmacenSesion {
  Future<SesionGuardada?> leer();
  Future<void> guardar(String token, Usuario? usuario);
  Future<void> borrar();
}

/// Guarda el token donde cada sistema guarda sus secretos:
/// EncryptedSharedPreferences en Android, Keychain en iOS y macOS,
/// credenciales de Windows, y WebCrypto en el navegador. Nunca en un
/// archivo de texto ni en SharedPreferences a secas, que se leen con
/// cualquier explorador de archivos en un teléfono con root.
class AlmacenSesionSeguro implements AlmacenSesion {
  AlmacenSesionSeguro({FlutterSecureStorage? almacen})
      : _almacen = almacen ?? const FlutterSecureStorage();

  static const claveToken = 'inventarios.token';
  static const claveUsuario = 'inventarios.usuario';

  final FlutterSecureStorage _almacen;

  @override
  Future<SesionGuardada?> leer() async {
    try {
      final token = await _almacen.read(key: claveToken);
      if (token == null || token.isEmpty) return null;

      final crudo = await _almacen.read(key: claveUsuario);
      Usuario? usuario;
      if (crudo != null && crudo.isNotEmpty) {
        final mapa = jsonDecode(crudo);
        if (mapa is Map<String, dynamic>) usuario = Usuario.desdeApi(mapa);
      }
      return SesionGuardada(token: token, usuario: usuario);
    } catch (_) {
      // Si lo guardado quedó ilegible, se empieza de cero antes que
      // arrancar la aplicación con basura.
      await borrar();
      return null;
    }
  }

  @override
  Future<void> guardar(String token, Usuario? usuario) async {
    await _almacen.write(key: claveToken, value: token);
    await _almacen.write(
      key: claveUsuario,
      value: usuario == null ? null : jsonEncode(usuario.aJson()),
    );
  }

  @override
  Future<void> borrar() async {
    await _almacen.delete(key: claveToken);
    await _almacen.delete(key: claveUsuario);
  }
}

/// Doble en memoria: lo que usan las pruebas y cualquier plataforma donde
/// el almacén seguro no esté disponible.
class AlmacenSesionMemoria implements AlmacenSesion {
  SesionGuardada? _guardada;

  @override
  Future<SesionGuardada?> leer() async => _guardada;

  @override
  Future<void> guardar(String token, Usuario? usuario) async {
    _guardada = SesionGuardada(token: token, usuario: usuario);
  }

  @override
  Future<void> borrar() async {
    _guardada = null;
  }
}
