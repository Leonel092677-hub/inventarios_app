# Inventario de bodega — Proyecto final

App móvil de gestión de inventarios en **Flutter + Material 3**, construida
siguiendo el archivo de Figma del examen (*Inventarios · Diseño del examen*)
y la misma arquitectura que el ejercicio de clase del docente.

> **Estado: en avance, sin entregar.** La consigna completa del examen en el
> EVA está bloqueada ("No disponible hasta que la actividad *Evaluación al
> docente* esté marcada como realizada"), de modo que este proyecto se
> construyó a partir de lo único disponible: el archivo de Figma del examen y
> los lineamientos trabajados en las tres unidades. Cuando se desbloquee la
> consigna habrá que contrastarla y ajustar lo que falte.

## Requisitos

- Flutter 3.50 o superior y Dart 3.14 (las versiones que pide el docente).

```
flutter pub get
flutter run
```

## Decisiones tomadas del Figma del examen

| En Figma | En el código |
|---|---|
| Semilla `#00695C` | `AppTheme.seed`, con `ColorScheme.fromSeed` |
| Tipografía Roboto | `fontFamily` del tema |
| Variables *Spacing* y *Radius* | `Spacing` y `Radii` en `core/theme/spacing.dart` |
| Un componente de Figma | Un widget de `lib/ui` |

Ningún widget escribe un color ni una medida sueltos: todo sale del tema. Por
eso el modo oscuro funciona sin una sola regla de estilo adicional.

## Modelo de datos (cabecera–detalle)

- **Productos** (cabecera): código, nombre, categoría, unidad, costo, mínimo,
  ubicación y **stock**.
- **Movimientos** (detalle): producto, tipo (entrada/salida), cantidad, fecha,
  motivo y responsable.

El `stock` y el `estado` del producto son **datos derivados**: no se escriben a
mano. El estado se calcula del stock frente al mínimo (disponible / bajo /
agotado) y el stock solo lo mueve un movimiento.

## La regla transaccional

Registrar un movimiento escribe el detalle **y** ajusta el stock de la cabecera
en una sola operación. Si la validación falla, no se guarda ninguna de las dos
cosas:

- una salida mayor que el stock disponible se rechaza;
- una cantidad menor o igual a cero se rechaza;
- no se elimina un producto con existencias.

`RepositorioMemoria` reproduce exactamente esa regla, lo que permite probarla
sin red. Al integrar Cloud Firestore, la misma lógica va dentro de
`runTransaction` y solo cambia la línea del arranque en `main.dart`.

## Gestión de estado

Tres flujos independientes registrados con `MultiProvider`:

| Flujo | Responsabilidad |
|---|---|
| `TemaProvider` | Interfaz: modo de tema y densidad de lista. No conoce los modelos. |
| `ProductosProvider` | Cabecera: lista, filtros, búsqueda y agregados. |
| `MovimientosProvider` | Transacciones: lista, filtros y estado de envío. |

Los dos de datos reciben el repositorio mediante `ChangeNotifierProxyProvider`.

## Estructura

```
lib/
  main.dart           arranque y elección del repositorio
  app.dart            MultiProvider + MaterialApp.router
  core/theme/         tokens de Figma y tema desde la semilla
  core/router/        go_router con StatefulShellRoute
  core/utils/         formatos, puntos de quiebre, normalización de texto
  data/models/        Producto, Movimiento, Categoria, enumerados
  data/mock/          datos de demostración
  data/repositorios/  interfaz + implementación en memoria
  estado/             los tres providers
  ui/                 atoms · molecules · organisms · templates · pages
test/                 7 pruebas de la regla transaccional
```

## Maquetación

Una sola plantilla (`AppShell`) resuelve los tres anchos de Material 3 con
`LayoutBuilder`: barra inferior por debajo de 600, riel lateral entre 600 y
839, riel extendido desde 840. Las listas se acotan a 840 px y se centran.

## Verificación

```
flutter analyze   # No issues found!
flutter test      # 7 pruebas
```

## Pendiente

- Contrastar con la consigna del examen cuando se desbloquee en el EVA.
- Integrar Cloud Firestore (`flutterfire configure`) y mover la regla
  transaccional a `runTransaction`.
- Autenticación real; hoy el ingreso solo valida el formato del correo.
- Persistir las preferencias de interfaz entre sesiones.

## Conexión con la API de Frameworks

La aplicación consume **api-inventarios**, la API REST del curso de
Frameworks (NestJS + Prisma + Supabase). La interfaz `InventarioRepository`
tiene dos implementaciones y la aplicación no sabe cuál está usando:

| Implementación | Cuándo se usa |
|---|---|
| `RepositorioMemoria` | Por omisión. Deja demostrar el prototipo sin servidor |
| `RepositorioApi` | Cuando se arranca con `API_URL` |

```bash
# contra la API local
flutter run -d chrome --dart-define=API_URL=http://localhost:3000

# contra la API publicada
flutter run -d chrome --dart-define=API_URL=https://api-inventarios.onrender.com
```

Con `API_URL`, la pantalla de login pide el token a `POST /auth/login`;
`ApiCliente` lo guarda y lo pone en la cabecera `Authorization` de cada
petición. Si la API responde `401`, el token se borra.

**La transacción vive en la API, no en la app.** Registrar un movimiento es
una sola petición a `POST /movimientos`: allí se escribe el movimiento y se
mueve el stock dentro de la misma transacción, con una actualización
condicional que impide el stock negativo. Si no alcanza, la API responde
`409` y la aplicación muestra el mensaje del servidor tal cual
(«Stock insuficiente: quedan 3 unidades») sin haber cambiado nada.

Como una API REST no empuja cambios, `RepositorioApi` alimenta los streams
con un refresco: después de cada escritura vuelve a pedir lo que cambió. Por
eso al registrar un movimiento se refrescan los dos listados, movimientos y
productos: la cabecera cambia junto con el detalle.

Las pruebas de `test/repositorio_api_test.dart` usan un adaptador falso de
Dio, así que comprueban la traducción del JSON y el manejo de errores sin
necesitar la API encendida.

> La API debe incluir en `CORS_ORIGIN` el origen desde el que se sirve la
> app cuando corre en web.
