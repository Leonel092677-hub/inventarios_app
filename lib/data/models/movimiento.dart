import 'enums.dart';

/// DETALLE. Cada movimiento pertenece a un producto.
class Movimiento {
  const Movimiento({
    required this.id,
    required this.productoId,
    required this.productoNombre,
    required this.tipo,
    required this.cantidad,
    required this.fecha,
    this.motivo = '',
    this.responsable = '',
  });

  final String id;
  final String productoId;
  final String productoNombre;
  final TipoMovimiento tipo;
  final int cantidad;
  final DateTime fecha;
  final String motivo;
  final String responsable;

  /// Lo que este movimiento le suma al stock de la cabecera.
  int get delta => tipo == TipoMovimiento.entrada ? cantidad : -cantidad;

  factory Movimiento.desdeMapa(String id, Map<String, dynamic> m) => Movimiento(
        id: id,
        productoId: m['productoId'] as String? ?? '',
        productoNombre: m['productoNombre'] as String? ?? '',
        tipo: TipoMovimiento.desde(m['tipo'] as String?),
        cantidad: (m['cantidad'] as num?)?.toInt() ?? 0,
        fecha: DateTime.tryParse(m['fecha'] as String? ?? '') ?? DateTime.now(),
        motivo: m['motivo'] as String? ?? '',
        responsable: m['responsable'] as String? ?? '',
      );

  Map<String, dynamic> aMapa() => {
        'productoId': productoId,
        'productoNombre': productoNombre,
        'tipo': tipo.api,
        'cantidad': cantidad,
        'fecha': fecha.toIso8601String(),
        'motivo': motivo,
        'responsable': responsable,
      };
}
