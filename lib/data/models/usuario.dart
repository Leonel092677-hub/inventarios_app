/// Los dos roles que define la API. El nombre que viaja por HTTP va en
/// mayúsculas (`ADMIN`, `BODEGUERO`); dentro de la aplicación se usa el
/// enum para que el compilador avise si alguien escribe mal el rol.
enum RolUsuario {
  admin('ADMIN', 'Administrador'),
  bodeguero('BODEGUERO', 'Bodeguero');

  const RolUsuario(this.api, this.etiqueta);

  final String api;
  final String etiqueta;

  /// Cualquier valor desconocido cae en el rol con menos permisos.
  /// Si la API agrega un rol nuevo, la aplicación no abre de más.
  static RolUsuario desdeApi(String? valor) {
    for (final r in RolUsuario.values) {
      if (r.api == valor) return r;
    }
    return RolUsuario.bodeguero;
  }
}

/// Quien tiene la sesión abierta.
class Usuario {
  const Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
  });

  final String id;
  final String nombre;
  final String email;
  final RolUsuario rol;

  /// Solo el ADMIN crea, edita y elimina categorías y productos.
  /// El BODEGUERO consulta todo y registra movimientos.
  bool get puedeEditarCatalogo => rol == RolUsuario.admin;

  /// Lo que se guarda en el almacén seguro. Mismo formato que manda la
  /// API, para que desdeApi sirva para leerlo de vuelta.
  Map<String, dynamic> aJson() => {
        'id': id,
        'nombre': nombre,
        'email': email,
        'rol': rol.api,
      };

  factory Usuario.desdeApi(Map<String, dynamic> m) => Usuario(
        id: '${m['id']}',
        nombre: m['nombre'] as String? ?? '',
        email: m['email'] as String? ?? '',
        rol: RolUsuario.desdeApi(m['rol'] as String?),
      );
}
