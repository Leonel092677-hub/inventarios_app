/// Lo que la API manda en el `meta` de toda lista: cuántos hay en total,
/// en qué página vamos, de qué tamaño, y cuántas páginas son.
class MetaPagina {
  const MetaPagina({
    required this.total,
    required this.pagina,
    required this.limite,
    required this.paginas,
  });

  final int total;
  final int pagina;
  final int limite;
  final int paginas;

  /// Quedan páginas por pedir.
  bool get hayMas => pagina < paginas;

  static const vacia = MetaPagina(total: 0, pagina: 1, limite: 0, paginas: 1);

  /// Si la API no mandara `meta`, se deduce de lo que llegó en vez de
  /// reventar: la aplicación se queda con una sola página.
  factory MetaPagina.desdeApi(Map<String, dynamic>? m, {required int filas}) {
    int leer(String clave, int siFalta) =>
        (m?[clave] as num?)?.toInt() ?? siFalta;

    return MetaPagina(
      total: leer('total', filas),
      pagina: leer('page', 1),
      limite: leer('limit', filas),
      paginas: leer('totalPages', 1),
    );
  }
}

/// Una página de resultados: los datos y su `meta`. Es la forma exacta en
/// la que responden `/categorias`, `/productos` y `/movimientos`.
class Pagina<T> {
  const Pagina({required this.elementos, required this.meta});

  final List<T> elementos;
  final MetaPagina meta;

  Pagina<R> mapear<R>(R Function(T) convertir) => Pagina<R>(
        elementos: elementos.map(convertir).toList(),
        meta: meta,
      );
}
