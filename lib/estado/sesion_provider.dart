import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api/api_cliente.dart';
import '../data/models/usuario.dart';
import '../data/repositorios/repositorio_api.dart';

/// Estado del inicio de sesión contra api-inventarios.
///
/// Cuando la aplicación corre con el repositorio en memoria no hay API,
/// así que [disponible] es false y el login deja pasar sin pedir nada:
/// el prototipo sigue funcionando sin servidor.
class SesionProvider extends ChangeNotifier {
  SesionProvider({ApiCliente? api, RepositorioApi? repositorio})
      : this._(api, repositorio);

  SesionProvider._(this._api, this._repositorio) {
    // Si la API tira el token por un 401, el router tiene que enterarse
    // para mandar al login sin esperar a que el usuario toque algo.
    _api?.onSesionVencida = () {
      _entroDemo = false;
      notifyListeners();
    };
  }

  final ApiCliente? _api;
  final RepositorioApi? _repositorio;

  bool _cargando = false;
  bool _restaurando = false;
  bool _entroDemo = false;
  String? _error;

  bool get disponible => _api != null;
  bool get cargando => _cargando;
  bool get restaurando => _restaurando;
  String? get error => _error;

  /// Con API hay sesion si hay token. Sin API, el modo demostracion la
  /// abre solo despues de pasar por el login, para que esa pantalla se
  /// siga viendo en el prototipo.
  bool get iniciada => disponible ? (_api?.haySesion ?? false) : _entroDemo;

  /// Sin API no hay usuario real. El prototipo corre como ADMIN para que
  /// se puedan ver y probar todas las pantallas sin servidor.
  static const _usuarioDemo = Usuario(
    id: '0',
    nombre: 'Modo demostración',
    email: 'demo@inventarios.local',
    rol: RolUsuario.admin,
  );

  Usuario get usuario => _api?.usuario ?? _usuarioDemo;

  /// La regla del diseño: solo el ADMIN ve crear, editar y eliminar.
  /// El BODEGUERO consulta todo y registra movimientos.
  bool get puedeEditarCatalogo => usuario.puedeEditarCatalogo;

  /// Devuelve true si se puede entrar. El mensaje de error, si lo hay,
  /// es el que escribió la API.
  Future<bool> entrar(String correo, String clave) async {
    final api = _api;
    if (api == null) return _entrarEnDemostracion();

    return _intentar(() async {
      await api.login(correo, clave);
      // Primera carga: el resto de la aplicación ya encuentra datos.
      await _repositorio?.cargar();
    });
  }

  /// Crea la cuenta y, si sale bien, entra con ella. La API decide el
  /// rol: toda cuenta nueva es BODEGUERO.
  Future<bool> registrarse(String nombre, String correo, String clave) async {
    final api = _api;
    if (api == null) return _entrarEnDemostracion();

    return _intentar(() async {
      await api.registro(nombre, correo, clave);
      await api.login(correo, clave);
      await _repositorio?.cargar();
    });
  }

  bool _entrarEnDemostracion() {
    _entroDemo = true;
    _error = null;
    notifyListeners();
    return true;
  }

  /// Se llama una vez al arrancar. Si quedo un token guardado del uso
  /// anterior, la sesion sigue abierta y no hay que volver a escribir la
  /// clave. No se le pregunta a la API si el token sirve: si ya vencio,
  /// la primera peticion devuelve 401 y el cliente lo borra solo.
  Future<void> restaurar() async {
    final api = _api;
    if (api == null) return;

    _restaurando = true;
    notifyListeners();
    try {
      if (await api.restaurar()) {
        // La carga va por detras: la aplicacion abre al instante y cada
        // lista muestra su esqueleto mientras llegan los datos.
        unawaited(_cargarSinRuido());
      }
    } on ApiError {
      // Token vencido o servidor caido: se arranca en el login.
    } finally {
      _restaurando = false;
      notifyListeners();
    }
  }

  Future<void> _cargarSinRuido() async {
    try {
      await _repositorio?.cargar();
    } on Object {
      // Cada lista muestra su propio error; aqui no hay nada que decir.
    }
  }

  Future<bool> _intentar(Future<void> Function() accion) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await accion();
      return true;
    } on ApiError catch (e) {
      _error = e.mensaje;
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void limpiarError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void salir() {
    unawaited(_api?.cerrarSesion() ?? Future<void>.value());
    _entroDemo = false;
    _error = null;
    notifyListeners();
  }
}
