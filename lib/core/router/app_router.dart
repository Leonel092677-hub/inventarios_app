import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/pages/categoria_form_page.dart';
import '../../ui/pages/categorias_page.dart';
import '../../ui/pages/inventario_page.dart';
import '../../ui/pages/login_page.dart';
import '../../ui/pages/movimiento_form_page.dart';
import '../../ui/pages/movimientos_page.dart';
import '../../ui/pages/perfil_page.dart';
import '../../ui/pages/producto_detalle_page.dart';
import '../../ui/pages/producto_form_page.dart';
import '../../ui/pages/registro_page.dart';
import '../../ui/pages/resumen_page.dart';
import '../../estado/sesion_provider.dart';
import '../../ui/templates/app_shell.dart';

final _raiz = GlobalKey<NavigatorState>();
final _shell = GlobalKey<NavigatorState>();

/// Las cuatro pestañas son las del diseño: Productos, Categorías,
/// Movimientos y Perfil. El resumen con gráficos se abre desde Perfil,
/// encima de la barra, para no añadir una quinta pestaña.
/// El redirect es la cerradura: escribir /productos a mano en la barra
/// del navegador no sirve de nada sin sesion. Ocultar botones es
/// comodidad; esto y los guards de la API son la seguridad.
GoRouter crearRouter(SesionProvider sesion) => GoRouter(
      navigatorKey: _raiz,
      initialLocation: '/login',
      // Cuando la sesion cambia (entrar, salir, un 401), el router
      // vuelve a evaluar el redirect sin que nadie lo empuje.
      refreshListenable: sesion,
      redirect: (_, estado) => rutaSegura(
        iniciada: sesion.iniciada,
        ruta: estado.matchedLocation,
      ),
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const LoginPage(),
          routes: [
            GoRoute(
              path: 'registro',
              parentNavigatorKey: _raiz,
              builder: (_, _) => const RegistroPage(),
            ),
          ],
        ),
        GoRoute(
          path: '/resumen',
          parentNavigatorKey: _raiz,
          builder: (_, _) => const ResumenPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, navegador) => AppShell(navegador: navegador),
          branches: [
            StatefulShellBranch(
              navigatorKey: _shell,
              routes: [
                GoRoute(
                  path: '/productos',
                  builder: (_, _) => const InventarioPage(),
                  routes: [
                    GoRoute(
                      path: 'nuevo',
                      parentNavigatorKey: _raiz,
                      builder: (_, _) => const ProductoFormPage(),
                    ),
                    GoRoute(
                      path: ':id',
                      parentNavigatorKey: _raiz,
                      builder: (_, s) => ProductoDetallePage(
                        productoId: s.pathParameters['id']!,
                      ),
                      routes: [
                        GoRoute(
                          path: 'editar',
                          parentNavigatorKey: _raiz,
                          builder: (_, s) => ProductoFormPage(
                            productoId: s.pathParameters['id'],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categorias',
                  builder: (_, _) => const CategoriasPage(),
                  routes: [
                    GoRoute(
                      path: 'nueva',
                      parentNavigatorKey: _raiz,
                      builder: (_, _) => const CategoriaFormPage(),
                    ),
                    GoRoute(
                      path: ':id',
                      parentNavigatorKey: _raiz,
                      builder: (_, s) => CategoriaFormPage(
                        categoriaId: s.pathParameters['id'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/movimientos',
                  builder: (_, _) => const MovimientosPage(),
                  routes: [
                    GoRoute(
                      path: 'nuevo',
                      parentNavigatorKey: _raiz,
                      builder: (_, _) => const MovimientoFormPage(),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/perfil',
                  builder: (_, _) => const PerfilPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );

/// La regla de acceso, escrita aparte para poder probarla sola: devuelve
/// a donde hay que mandar al usuario, o null si la ruta que pidio esta
/// bien para el estado de su sesion.
String? rutaSegura({required bool iniciada, required String ruta}) {
  final enLaPuerta = ruta == '/login' || ruta == '/login/registro';

  // Sin sesion solo se puede estar en el login o en crear cuenta.
  if (!iniciada) return enLaPuerta ? null : '/login';

  // Con la sesion abierta, el login no tiene nada que hacer.
  if (enLaPuerta) return '/productos';

  return null;
}
