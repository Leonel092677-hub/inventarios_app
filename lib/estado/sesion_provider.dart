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

  SesionProvider._(this._api, this._repositorio);

  final ApiCliente? _api;
  final RepositorioApi? _repositorio;

  bool _cargando = false;
  String? _error;

  bool get disponible => _api != null;
  bool get cargando => _cargando;
  String? get error => _error;
  bool get iniciada => _api?.haySesion ?? true;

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
    if (api == null) return true;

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
    if (api == null) return true;

    return _intentar(() async {
      await api.registro(nombre, correo, clave);
      await api.login(correo, clave);
      await _repositorio?.cargar();
    });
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
    _api?.cerrarSesion();
    _error = null;
    notifyListeners();
  }
}
