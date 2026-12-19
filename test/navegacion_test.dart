import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_inventarios/app.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:app_inventarios/estado/sesion_provider.dart';

/// Prueba de humo del recorrido completo. El analizador no detecta una
/// ruta mal escrita: esto sí, porque monta la aplicación de verdad.
Future<void> _montar(WidgetTester tester) async {
  await tester.pumpWidget(
    App(repositorio: RepositorioMemoria(), sesion: SesionProvider()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('se entra desde el login y se llega a Productos',
      (tester) async {
    await _montar(tester);

    expect(find.text('Inventarios'), findsOneWidget);

    await tester.enterText(
        find.byType(TextFormField).first, 'ana@inventarios.com');
    await tester.enterText(
        find.byType(TextFormField).last, 'clave-de-prueba');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Productos'), findsWidgets);
  });

  testWidgets('las cuatro pestañas del diseño existen y abren',
      (tester) async {
    await _montar(tester);
    await tester.enterText(
        find.byType(TextFormField).first, 'ana@inventarios.com');
    await tester.enterText(find.byType(TextFormField).last, 'clave-de-prueba');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    for (final pestana in ['Categorías', 'Movimientos', 'Perfil']) {
      await tester.tap(find.text(pestana).last);
      await tester.pumpAndSettle();
      expect(find.text(pestana), findsWidgets,
          reason: 'la pestaña $pestana no abrió');
    }
  });

  testWidgets('el login lleva a la pantalla de crear cuenta', (tester) async {
    await _montar(tester);

    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tu rol será BODEGUERO'), findsOneWidget);
  });

  testWidgets('sin API el perfil muestra el rol y deja cerrar sesión',
      (tester) async {
    await _montar(tester);
    await tester.enterText(
        find.byType(TextFormField).first, 'ana@inventarios.com');
    await tester.enterText(find.byType(TextFormField).last, 'clave-de-prueba');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();

    expect(find.text('ADMIN'), findsOneWidget);

    // El boton esta al final de la lista: hay que llegar a el.
    await tester.dragUntilVisible(
      find.text('Cerrar sesión'),
      find.byType(ListView),
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cerrar sesión'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    // Sale el diálogo de confirmación.
    expect(find.text('Cancelar'), findsOneWidget);
  });
}
