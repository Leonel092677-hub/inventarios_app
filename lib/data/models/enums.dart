/// Un movimiento suma o resta existencias. Es la transacción del sistema.
enum TipoMovimiento {
  entrada('ENTRADA', 'Entrada'),
  salida('SALIDA', 'Salida');

  const TipoMovimiento(this.api, this.label);
  final String api;
  final String label;

  static TipoMovimiento desde(String? valor) => values.firstWhere(
        (t) => t.api == valor,
        orElse: () => TipoMovimiento.entrada,
      );
}

/// Estado derivado del stock frente al mínimo, nunca escrito a mano.
enum EstadoStock {
  disponible('DISPONIBLE', 'Disponible'),
  bajo('BAJO', 'Stock bajo'),
  agotado('AGOTADO', 'Agotado');

  const EstadoStock(this.api, this.label);
  final String api;
  final String label;

  static EstadoStock desde(String? valor) => values.firstWhere(
        (e) => e.api == valor,
        orElse: () => EstadoStock.disponible,
      );

  static EstadoStock calcular(int stock, int minimo) {
    if (stock <= 0) return EstadoStock.agotado;
    if (stock <= minimo) return EstadoStock.bajo;
    return EstadoStock.disponible;
  }
}
