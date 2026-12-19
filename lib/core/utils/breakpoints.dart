/// Clases de ventana de Material 3.
enum Ancho { compacto, medio, expandido }

Ancho anchoDe(double ancho) {
  if (ancho < 600) return Ancho.compacto;
  if (ancho < 840) return Ancho.medio;
  return Ancho.expandido;
}
