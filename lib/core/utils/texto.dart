const _conTilde = 'áéíóúüñÁÉÍÓÚÜÑ';
const _sinTilde = 'aeiouunAEIOUUN';

/// Minúsculas y sin tildes, para que «articulo» encuentre «Artículo».
String normalizar(String texto) {
  final buffer = StringBuffer();
  for (final caracter in texto.toLowerCase().split('')) {
    final i = _conTilde.indexOf(caracter);
    buffer.write(i >= 0 ? _sinTilde[i] : caracter);
  }
  return buffer.toString();
}

bool contiene(String texto, String consulta) =>
    normalizar(texto).contains(normalizar(consulta));
