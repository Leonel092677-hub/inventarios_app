import 'package:material_ui/material_ui.dart';

import '../data/api/api_cliente.dart';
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

  /// Devuelve true si se puede entrar. El mensaje de error, si lo hay,
  /// es el que escribió la API.
  Future<bool> entrar(String correo, String clave) async {
    final api = _api;
    if (api == null) return true;

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await api.login(correo, clave);
      // Primera carga: el resto de la aplicación ya encuentra datos.
      await _repositorio?.cargar();
      return true;
    } on ApiError catch (e) {
      _error = e.mensaje;
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void salir() {
    _api?.cerrarSesion();
    notifyListeners();
  }
}
