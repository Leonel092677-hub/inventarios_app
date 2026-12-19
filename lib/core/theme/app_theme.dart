import 'package:material_ui/material_ui.dart';

import 'spacing.dart';

/// Tema de la aplicación. Toda la paleta se deriva de una sola semilla,
/// la que fija el archivo de Figma del examen.
abstract final class AppTheme {
  static const seed = Color(0xFF00695C);
  static const fuente = 'Roboto';

  static ThemeData get light =>
      _base(ColorScheme.fromSeed(seedColor: seed));

  static ThemeData get dark => _base(
        ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      );

  static ThemeData _base(ColorScheme esquema) => ThemeData(
        colorScheme: esquema,
        useMaterial3: true,
        fontFamily: fuente,
        scaffoldBackgroundColor: esquema.surface,
        appBarTheme: AppBarTheme(
          backgroundColor: esquema.surface,
          foregroundColor: esquema.onSurface,
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: esquema.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Radii.xs),
          ),
          filled: true,
          fillColor: esquema.surfaceContainerLowest,
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
        ),
      );
}
