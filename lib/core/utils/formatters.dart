const _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String formatFecha(DateTime? fecha) {
  if (fecha == null) return '--';
  final dia = fecha.day.toString().padLeft(2, '0');
  return '$dia ${_meses[fecha.month - 1]} ${fecha.year}';
}

String formatMoneda(double valor) => '\$${valor.toStringAsFixed(2)}';

String formatCantidad(int cantidad, String unidad) => '$cantidad $unidad';
