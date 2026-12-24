# Inventarios

Aplicación móvil de control de inventario de bodega, en Flutter y Material 3.
Es el proyecto final de **Aplicaciones Móviles** y consume la API del proyecto
final de **Frameworks**, que publicamos aparte.

| | |
|---|---|
| **API** | https://api-inventarios-nnmo.onrender.com |
| **Estado de la API** | https://api-inventarios-nnmo.onrender.com/health |
| **Código de la API** | https://github.com/Leonel092677-hub/api-inventarios |
| **APK** | en la pestaña *Releases* de este repositorio |

> La API está en el plan gratuito de Render: tras un rato sin uso se apaga y
> la primera petición puede tardar unos cincuenta segundos. La segunda ya
> responde normal.

## Equipo

| Integrante | GitHub |
|---|---|
| Leonel Alejandro Zambrano Uriña | @Leonel092677-hub |
| Edwin Ismael García García | @Ismael-AITEC |
| Nallely Johanna Zurita Mosquera | @Nallely-AITEC |

## La aplicación

| Acceso | Productos | Categorías |
|---|---|---|
| ![Acceso](docs/capturas/01-acceso.jpg) | ![Productos](docs/capturas/02-productos.jpg) | ![Categorías](docs/capturas/03-categorias.jpg) |

| Movimientos | Perfil | Resumen |
|---|---|---|
| ![Movimientos](docs/capturas/04-movimientos.jpg) | ![Perfil](docs/capturas/05-perfil.jpg) | ![Resumen](docs/capturas/06-resumen.jpg) |

## Qué hace

Dos tablas maestras y una transaccional.

- **Productos** (maestra): código, nombre, categoría, unidad, costo, mínimo,
  ubicación y stock.
- **Categorías** (maestra): agrupan los productos.
- **Movimientos** (transaccional): producto, entrada o salida, cantidad,
  fecha, motivo y responsable.

El stock y el estado del producto no se escriben a mano: el estado sale de
comparar el stock con el mínimo (disponible, bajo, agotado) y el stock solo
lo mueve un movimiento.

## La regla que no se puede romper

Registrar un movimiento escribe el detalle **y** ajusta el stock de la
cabecera, o no hace ninguna de las dos cosas. Una salida mayor que el stock
se rechaza, una cantidad de cero o menos se rechaza, y no se borra un
producto con existencias.

Esa transacción vive en la API, no en la aplicación: registrar un movimiento
es una sola petición a `POST /movimientos`, y allí dentro se escribe el
movimiento y se mueve el stock en la misma transacción. Si no alcanza, la API
responde `409` y la aplicación muestra el mensaje del servidor tal cual
(«Stock insuficiente: quedan 3 unidades») sin haber cambiado nada.

## Roles

| Rol | Puede |
|---|---|
| ADMIN | Todo: crear, editar y eliminar productos y categorías, y registrar movimientos |
| BODEGUERO | Consultar todo y registrar movimientos |

La interfaz esconde los botones que el rol no puede usar, pero el control de
verdad está en la API: aunque alguien llegue a la petición por otro camino,
el servidor responde `403`.

## Cómo correrla

```bash
flutter pub get

# con datos de ejemplo, sin servidor
flutter run

# contra la API publicada
flutter run --dart-define=API_URL=https://api-inventarios-nnmo.onrender.com

# contra la API en local
flutter run --dart-define=API_URL=http://localhost:3000
```

Sin `API_URL` la aplicación usa un repositorio en memoria con datos de
ejemplo. Es el modo con el que se tomaron las capturas de arriba y el que
permite enseñar el prototipo sin depender del servidor.

### Generar el APK

```bash
flutter build apk --release --dart-define=API_URL=https://api-inventarios-nnmo.onrender.com
```

Queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Cómo está armada

```
lib/
  main.dart           arranque: elige repositorio en memoria o contra la API
  app.dart            MultiProvider + MaterialApp.router
  core/theme/         el color semilla y las medidas del Figma
  core/router/        go_router con StatefulShellRoute
  core/utils/         formatos, puntos de quiebre, normalización de texto
  data/models/        Producto, Movimiento, Categoria, Usuario, enumerados
  data/api/           cliente Dio, almacén cifrado del token y errores
  data/repositorios/  la interfaz y sus dos implementaciones
  estado/             los providers
  ui/                 atoms · molecules · organisms · templates · pages
test/                 57 pruebas
```

### Una interfaz, dos implementaciones

`InventarioRepository` es una interfaz. `RepositorioMemoria` la cumple con
datos de ejemplo y `RepositorioApi` hablando con el servidor. La aplicación
no sabe cuál está usando: `main.dart` elige una y el resto del código es
idéntico. Por eso cambiar de datos de ejemplo a la API real no tocó ni una
pantalla ni un provider.

### Estado

| Flujo | De qué se ocupa |
|---|---|
| `TemaProvider` | Interfaz: modo claro u oscuro y densidad de la lista |
| `ProductosProvider` | Productos: lista, filtros, búsqueda y totales |
| `MovimientosProvider` | Movimientos: lista, filtros y estado del envío |
| `SesionProvider` | Acceso, registro, rol del usuario, restaurar la sesión al abrir y cierre de sesión |

### Maquetación

Una sola plantilla (`AppShell`) resuelve los tres anchos de Material 3 con
`LayoutBuilder`: barra inferior por debajo de 600, riel lateral entre 600 y
839, riel extendido desde 840. Las listas se acotan a 840 px y se centran.

### Del Figma al código

| En el Figma del examen | En el código |
|---|---|
| Semilla `#00695C` | `AppTheme.seed`, con `ColorScheme.fromSeed` |
| Tipografía Roboto | `fontFamily` del tema |
| Variables *Spacing* y *Radius* | `Spacing` y `Radii` en `core/theme/spacing.dart` |
| Un componente de Figma | Un widget de `lib/ui` |

Ningún widget escribe un color ni una medida sueltos: todo sale del tema. Por
eso el modo oscuro funciona sin una sola regla de estilo adicional.

### Las listas: cuatro estados y páginas

Cada lista pasa por cuatro estados y los cuatro están dibujados: **cargando**
con un esqueleto que tiene la forma de las fichas que vienen, **error** con el
botón Reintentar, **vacío** —y uno distinto cuando el vacío lo causó un
filtro— y la lista. Un círculo girando no dice qué va a aparecer ni reserva el
sitio; el esqueleto hace las dos cosas, así la pantalla no salta cuando entran
los datos de verdad.

El historial de movimientos se filtra por tipo y por producto, los dos a la
vez si hace falta.

La API responde `{ data, meta }` en toda lista, y el `meta` dice el total, la
página, el tamaño y cuántas páginas son. `MetaPagina` lo lee y el repositorio
recorre las páginas siguiendo `totalPages` hasta traerlas todas, de 50 en 50.
Antes pedía `limit: 100` y se conformaba: con el producto 101 la aplicación
habría mostrado 100 sin avisar de nada.

Las trae todas de golpe, y no una página a demanda, porque el buscador, el
filtro por estado de stock y el conteo de productos por categoría trabajan
sobre el catálogo entero. Con un catálogo de miles de productos el paso
siguiente sería mover esos tres al servidor y pedir las páginas según se
desplaza la lista.

## Verificación

```bash
flutter analyze   # No issues found!
flutter test      # 57 pruebas
```

Las pruebas no necesitan red. Las de la regla del inventario corren contra el
repositorio en memoria, y las del cliente usan un adaptador falso de Dio, así
que comprueban la traducción del JSON y el manejo de errores con la API
apagada.

## Seguridad

El token se guarda con `flutter_secure_storage`, que usa lo que cada sistema
tiene para guardar secretos: `EncryptedSharedPreferences` en Android,
Keychain en iOS y macOS, el administrador de credenciales en Windows y
WebCrypto en el navegador. Nunca en un archivo de texto ni en
`SharedPreferences` a secas, que se leen con cualquier explorador de archivos
en un teléfono con root.

De ahí salen otras dos cosas. Al abrir la aplicación, `SesionProvider.restaurar()`
levanta el token guardado y entra directo al inventario, sin volver a pedir la
clave; no le pregunta a la API si el token sigue sirviendo, porque la primera
petición ya lo dirá. Y si esa petición responde `401`, el cliente borra el
token del almacén y avisa al router, que manda al acceso sin esperar a que el
usuario toque nada.

Las rutas están cerradas con el `redirect` de `go_router`, no solo
escondiendo botones. Escribir `/productos` a mano en la barra del navegador
sin haber entrado devuelve al acceso, y al revés: con la sesión abierta, el
acceso devuelve al inventario. La regla vive en `rutaSegura()`, una función
suelta que las pruebas comprueban caso por caso.

La dirección de la API se pasa como variable de compilación: no hay
ninguna dirección ni credencial escrita en el código ni en el historial del
repositorio. El APK se firma con la clave de depuración, así que tampoco
hay un archivo de firma versionado.
