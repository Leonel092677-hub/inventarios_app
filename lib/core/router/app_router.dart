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
import '../../ui/templates/app_shell.dart';

final _raiz = GlobalKey<NavigatorState>();
final _shell = GlobalKey<NavigatorState>();

/// Las cuatro pestañas son las del diseño: Productos, Categorías,
/// Movimientos y Perfil. El resumen con gráficos se abre desde Perfil,
/// encima de la barra, para no añadir una quinta pestaña.
GoRouter crearRouter() => GoRouter(
      navigatorKey: _raiz,
      initialLocation: '/login',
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
