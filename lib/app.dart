import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositorios/inventario_repository.dart';
import 'estado/categorias_provider.dart';
import 'estado/movimientos_provider.dart';
import 'estado/productos_provider.dart';
import 'estado/sesion_provider.dart';
import 'estado/tema_provider.dart';

class App extends StatefulWidget {
  const App({super.key, required this.repositorio, required this.sesion});

  final InventarioRepository repositorio;
  final SesionProvider sesion;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _router = crearRouter(widget.sesion);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TemaProvider()),
        ChangeNotifierProvider<SesionProvider>.value(value: widget.sesion),
        Provider<InventarioRepository>.value(value: widget.repositorio),
        ChangeNotifierProxyProvider<InventarioRepository, CategoriasProvider>(
          create: (ctx) =>
              CategoriasProvider(ctx.read<InventarioRepository>()),
          update: (_, repo, anterior) => anterior ?? CategoriasProvider(repo),
        ),
        ChangeNotifierProxyProvider<InventarioRepository, ProductosProvider>(
          create: (ctx) =>
              ProductosProvider(ctx.read<InventarioRepository>()),
          update: (_, repo, anterior) => anterior ?? ProductosProvider(repo),
        ),
        ChangeNotifierProxyProvider<InventarioRepository,
            MovimientosProvider>(
          create: (ctx) =>
              MovimientosProvider(ctx.read<InventarioRepository>()),
          update: (_, repo, anterior) =>
              anterior ?? MovimientosProvider(repo),
        ),
      ],
      child: Consumer<TemaProvider>(
        builder: (_, tema, _) => MaterialApp.router(
          title: 'Inventario de bodega',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: tema.modo,
          routerConfig: _router,
        ),
      ),
    );
  }
}
