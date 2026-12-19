import 'package:material_ui/material_ui.dart';

/// FLUJO 1 - INTERFAZ. Solo preferencias visuales: no conoce el
/// repositorio ni los modelos de datos.
class TemaProvider extends ChangeNotifier {
  ThemeMode _modo = ThemeMode.system;
  bool _listaCompacta = false;

  ThemeMode get modo => _modo;
  bool get listaCompacta => _listaCompacta;
  bool get esOscuro => _modo == ThemeMode.dark;

  void alternarOscuro(bool oscuro) {
    _modo = oscuro ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void alternarCompacta(bool valor) {
    _listaCompacta = valor;
    notifyListeners();
  }
}
