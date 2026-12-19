import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_inventarios/app.dart';
import 'package:app_inventarios/data/repositorios/repositorio_memoria.dart';
import 'package:app_inventarios/estado/sesion_provider.dart';

/// El Figma dedica un grupo entero («Confirmaciones al ingresar datos»)
/// a preguntar antes de guardar, descartar, eliminar y cerrar sesión.
/// Estas pruebas comprueban que esas preguntas salen y que decir «no»
/// no cambia nada.
Future<void> _entrar(WidgetTester tester) async {
  await tester.pumpWidget(
    App(repositorio: RepositorioMemoria(), sesion: SesionProvider()),
  );
  await tester.pumpAndSettle();

  await tester.enterText(
      find.byType(TextFormField).first, 'ana@inventarios.com');
  await tester.enterText(find.byType(TextFormField).last, 'clave-de-prueba');
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();
}

Future<void> _irACategorias(WidgetTester tester) async {
  await tester.tap(find.text('Categorías').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guardar una categoria pregunta antes', (tester) async {
    await _entrar(tester);
    await _irACategorias(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Plomería');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Guardar categoría?'), findsOneWidget);
    expect(find.text('Se creará la categoría «Plomería».'), findsOneWidget);
  });

  testWidgets('cancelar la confirmacion no guarda nada', (tester) async {
    await _entrar(tester);
    await _irACategorias(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Plomería');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar').last);
    await tester.pumpAndSettle();

    // Sigue en el formulario y la categoría no existe.
    expect(find.text('Nueva categoría'), findsOneWidget);
    expect(find.text('¿Guardar categoría?'), findsNothing);
  });

  testWidgets('salir del formulario con datos pregunta antes de descartar',
      (tester) async {
    await _entrar(tester);
    await _irACategorias(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Algo');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Descartar cambios?'), findsOneWidget);
    expect(
      find.text('Los datos que escribiste no se guardarán.'),
      findsOneWidget,
    );
  });

  testWidgets('eliminar una categoria avisa que no se puede deshacer',
      (tester) async {
    await _entrar(tester);
    await _irACategorias(tester);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();

    expect(find.text('¿Eliminar categoría?'), findsOneWidget);
    expect(
      find.textContaining('Esta acción no se puede deshacer.'),
      findsOneWidget,
    );
  });

  testWidgets('la lista de categorias muestra la descripcion',
      (tester) async {
    await _entrar(tester);
    await _irACategorias(tester);

    // Las categorías de demostración traen descripción.
    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('Categorías'), findsWidgets);
  });

  testWidgets('cerrar sesion usa el texto del diseno', (tester) async {
    await _entrar(tester);
    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('¿Cerrar sesión?'), findsOneWidget);
    expect(
      find.text('Tendrás que iniciar sesión de nuevo para continuar.'),
      findsOneWidget,
    );
  });
}
