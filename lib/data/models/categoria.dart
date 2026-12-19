class Categoria {
  const Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
  });

  final String id;
  final String nombre;

  /// La API la trae opcional, y el diseño la muestra bajo el nombre en
  /// la lista de categorías.
  final String? descripcion;

  factory Categoria.desdeMapa(String id, Map<String, dynamic> m) => Categoria(
        id: id,
        nombre: m['nombre'] as String? ?? '',
        descripcion: m['descripcion'] as String?,
      );

  Map<String, dynamic> aMapa() => {
        'nombre': nombre,
        if (descripcion != null) 'descripcion': descripcion,
      };
}
