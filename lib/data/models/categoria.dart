class Categoria {
  const Categoria({required this.id, required this.nombre});

  final String id;
  final String nombre;

  factory Categoria.desdeMapa(String id, Map<String, dynamic> m) =>
      Categoria(id: id, nombre: m['nombre'] as String? ?? '');

  Map<String, dynamic> aMapa() => {'nombre': nombre};
}
