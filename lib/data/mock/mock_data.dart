import '../models/categoria.dart';
import '../models/enums.dart';
import '../models/movimiento.dart';
import '../models/producto.dart';

/// Datos de demostración del prototipo. En la versión final los
/// reemplaza Cloud Firestore, con el mismo repositorio por delante.
const categoriasDemo = <Categoria>[
  Categoria(
      id: 'cat-1',
      nombre: 'Herramientas',
      descripcion: 'Manuales y eléctricas'),
  Categoria(
      id: 'cat-2',
      nombre: 'Repuestos',
      descripcion: 'Piezas de recambio'),
  Categoria(
      id: 'cat-3',
      nombre: 'Lubricantes',
      descripcion: 'Aceites y grasas'),
  Categoria(
      id: 'cat-4',
      nombre: 'Seguridad',
      descripcion: 'Equipo de protección personal'),
];

const productosDemo = <Producto>[
  Producto(
    id: 'pr-1', codigo: 'IN-0001', nombre: 'Taladro percutor',
    categoriaId: 'cat-1', categoriaNombre: 'Herramientas',
    unidad: 'u', costo: 185.00, stock: 12, minimo: 4, ubicacion: 'Pasillo A',
  ),
  Producto(
    id: 'pr-2', codigo: 'IN-0002', nombre: 'Rodamiento 6204',
    categoriaId: 'cat-2', categoriaNombre: 'Repuestos',
    unidad: 'u', costo: 8.50, stock: 3, minimo: 10, ubicacion: 'Pasillo B',
  ),
  Producto(
    id: 'pr-3', codigo: 'IN-0003', nombre: 'Aceite hidráulico ISO 68',
    categoriaId: 'cat-3', categoriaNombre: 'Lubricantes',
    unidad: 'gl', costo: 32.00, stock: 0, minimo: 5, ubicacion: 'Bodega 2',
  ),
  Producto(
    id: 'pr-4', codigo: 'IN-0004', nombre: 'Casco de seguridad',
    categoriaId: 'cat-4', categoriaNombre: 'Seguridad',
    unidad: 'u', costo: 14.90, stock: 40, minimo: 15, ubicacion: 'Pasillo C',
  ),
  Producto(
    id: 'pr-5', codigo: 'IN-0005', nombre: 'Juego de llaves mixtas',
    categoriaId: 'cat-1', categoriaNombre: 'Herramientas',
    unidad: 'jgo', costo: 65.00, stock: 7, minimo: 3, ubicacion: 'Pasillo A',
  ),
  Producto(
    id: 'pr-6', codigo: 'IN-0006', nombre: 'Guantes anticorte',
    categoriaId: 'cat-4', categoriaNombre: 'Seguridad',
    unidad: 'par', costo: 6.20, stock: 9, minimo: 20, ubicacion: 'Pasillo C',
  ),
];

final movimientosDemo = <Movimiento>[
  Movimiento(
    id: 'mv-1', productoId: 'pr-1', productoNombre: 'Taladro percutor',
    tipo: TipoMovimiento.entrada, cantidad: 12,
    fecha: DateTime(2026, 11, 3), motivo: 'Compra orden 4412',
    responsable: 'Bodega',
  ),
  Movimiento(
    id: 'mv-2', productoId: 'pr-2', productoNombre: 'Rodamiento 6204',
    tipo: TipoMovimiento.entrada, cantidad: 20,
    fecha: DateTime(2026, 11, 10), motivo: 'Compra orden 4420',
    responsable: 'Bodega',
  ),
  Movimiento(
    id: 'mv-3', productoId: 'pr-2', productoNombre: 'Rodamiento 6204',
    tipo: TipoMovimiento.salida, cantidad: 17,
    fecha: DateTime(2026, 12, 1), motivo: 'Mantenimiento línea 2',
    responsable: 'Taller',
  ),
  Movimiento(
    id: 'mv-4', productoId: 'pr-4', productoNombre: 'Casco de seguridad',
    tipo: TipoMovimiento.entrada, cantidad: 40,
    fecha: DateTime(2026, 11, 20), motivo: 'Dotación anual',
    responsable: 'Seguridad',
  ),
  Movimiento(
    id: 'mv-5', productoId: 'pr-6', productoNombre: 'Guantes anticorte',
    tipo: TipoMovimiento.salida, cantidad: 11,
    fecha: DateTime(2026, 12, 5), motivo: 'Entrega a planta',
    responsable: 'Seguridad',
  ),
];
