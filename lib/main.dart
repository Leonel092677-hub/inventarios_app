import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/api/api_cliente.dart';
import 'data/repositorios/inventario_repository.dart';
import 'data/repositorios/repositorio_api.dart';
import 'data/repositorios/repositorio_memoria.dart';
import 'estado/sesion_provider.dart';

/// Dirección de api-inventarios. Vacía, la aplicación corre con datos en
/// memoria, que es como se demuestra el prototipo sin servidor:
///
///   flutter run -d chrome --dart-define=API_URL=http://localhost:3000
const String apiUrl = String.fromEnvironment('API_URL');

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  late final InventarioRepository repositorio;
  late final SesionProvider sesion;

  if (apiUrl.isEmpty) {
    repositorio = RepositorioMemoria();
    sesion = SesionProvider();
  } else {
    final api = ApiCliente(baseUrl: apiUrl);
    final repoApi = RepositorioApi(api);
    repositorio = repoApi;
    sesion = SesionProvider(api: api, repositorio: repoApi);
  }

  runApp(App(repositorio: repositorio, sesion: sesion));
}
