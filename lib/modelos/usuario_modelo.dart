class UsuarioModelo {
  final int id;
  final String usuario;
  final String nombre;
  final String correo;
  final int idRol;
  final String nombreRol;
  final int idSucursal;
  final String nombreSucursal;
  final bool activo;
  final int? idUsuarioRegistro;
  final String fechaRegistro;

  const UsuarioModelo({
    required this.id,
    required this.usuario,
    required this.nombre,
    required this.correo,
    required this.idRol,
    required this.nombreRol,
    required this.idSucursal,
    required this.nombreSucursal,
    required this.activo,
    required this.idUsuarioRegistro,
    required this.fechaRegistro,
  });

  // Funcionalidad de la función: Convierte un mapa JSON del backend en una instancia de UsuarioModelo.
  factory UsuarioModelo.fromJson(Map<String, dynamic> json) {
    int idLeido = 0;
    if (json['id'] is int) {
      idLeido = json['id'] as int;
    }

    int idRolLeido = 0;
    if (json['id_rol'] is int) {
      idRolLeido = json['id_rol'] as int;
    }

    int idSucursalLeido = 0;
    if (json['id_sucursal'] is int) {
      idSucursalLeido = json['id_sucursal'] as int;
    }

    int? idRegistroLeido;
    if (json['id_usuario_registro'] is int) {
      idRegistroLeido = json['id_usuario_registro'] as int;
    }

    bool estaActivo = true;
    if (json['activo'] is bool) {
      estaActivo = json['activo'] as bool;
    }

    return UsuarioModelo(
      id: idLeido,
      usuario: (json['user'] ?? '').toString(),
      nombre: (json['nombre'] ?? '').toString(),
      correo: (json['email'] ?? '').toString(),
      idRol: idRolLeido,
      nombreRol: (json['nombre_rol'] ?? '').toString(),
      idSucursal: idSucursalLeido,
      nombreSucursal: (json['nombre_sucursal'] ?? '').toString(),
      activo: estaActivo,
      idUsuarioRegistro: idRegistroLeido,
      fechaRegistro: (json['fecha_registro'] ?? '').toString(),
    );
  }

  // Funcionalidad de la función: Convierte la instancia de UsuarioModelo a un mapa JSON con claves de base de datos.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': usuario,
      'nombre': nombre,
      'email': correo,
      'id_rol': idRol,
      'nombre_rol': nombreRol,
      'id_sucursal': idSucursal,
      'nombre_sucursal': nombreSucursal,
      'activo': activo,
      'id_usuario_registro': idUsuarioRegistro,
      'fecha_registro': fechaRegistro,
    };
  }
}
