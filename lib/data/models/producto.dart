import 'enums.dart';

/// CABECERA. El stock es un dato derivado de los movimientos: solo lo
/// modifica la operación que además escribe el movimiento.
class Producto {
  const Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    required this.categoriaId,
    required this.categoriaNombre,
    required this.unidad,
    required this.costo,
    this.descripcion,
    this.stock = 0,
    this.minimo = 0,
    this.ubicacion,
  });

  final String id;
  final String codigo;
  final String nombre;
  final String categoriaId;
  final String categoriaNombre;
  final String unidad;
  final double costo;

  /// El diseño la pide en el formulario y la muestra en el detalle.
  final String? descripcion;

  final int stock;
  final int minimo;
  final String? ubicacion;

  EstadoStock get estado => EstadoStock.calcular(stock, minimo);
  double get valorInventario => stock * costo;

  Producto copiar({int? stock}) => Producto(
        id: id,
        codigo: codigo,
        nombre: nombre,
        categoriaId: categoriaId,
        categoriaNombre: categoriaNombre,
        unidad: unidad,
        costo: costo,
        descripcion: descripcion,
        stock: stock ?? this.stock,
        minimo: minimo,
        ubicacion: ubicacion,
      );

  factory Producto.desdeMapa(String id, Map<String, dynamic> m) => Producto(
        id: id,
        codigo: m['codigo'] as String? ?? '',
        nombre: m['nombre'] as String? ?? '',
        categoriaId: m['categoriaId'] as String? ?? '',
        categoriaNombre: m['categoriaNombre'] as String? ?? '',
        unidad: m['unidad'] as String? ?? 'u',
        costo: (m['costo'] as num?)?.toDouble() ?? 0,
        stock: (m['stock'] as num?)?.toInt() ?? 0,
        minimo: (m['minimo'] as num?)?.toInt() ?? 0,
        ubicacion: m['ubicacion'] as String?,
      );

  Map<String, dynamic> aMapa() => {
        'codigo': codigo,
        'nombre': nombre,
        'categoriaId': categoriaId,
        'categoriaNombre': categoriaNombre,
        'unidad': unidad,
        'costo': costo,
        'stock': stock,
        'minimo': minimo,
        'ubicacion': ubicacion,
        'estado': estado.api,
      };
}
