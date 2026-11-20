class IncidenciaModelo {
  final int id;
  final int idKardex;
  final int idTipoIncidencia;
  final String nombreTipoIncidencia;
  final String observaciones;
  final String foto;
  final double? latitud;
  final double? longitud;
  final int idUsuario;
  final String nombreUsuario;
  final String fechaRegistro;
  final String? fechaEdicion;

  const IncidenciaModelo({
    required this.id,
    required this.idKardex,
    required this.idTipoIncidencia,
    required this.nombreTipoIncidencia,
    required this.observaciones,
    required this.foto,
    required this.latitud,
    required this.longitud,
    required this.idUsuario,
    required this.nombreUsuario,
    required this.fechaRegistro,
    required this.fechaEdicion,
  });

  // Funcionalidad de la función: Convierte de forma segura un valor dinámico a entero.
  static int _leerEntero(dynamic valor) {
    if (valor is int) {
      return valor;
    }
    if (valor is String) {
      final int? convertido = int.tryParse(valor);
      if (convertido != null) {
        return convertido;
      }
    }
    return 0;
  }

  // Funcionalidad de la función: Convierte de forma segura un valor dinámico a decimal opcional.
  static double? _leerDecimalOpcional(dynamic valor) {
    if (valor == null) {
      return null;
    }
    if (valor is double) {
      return valor;
    }
    if (valor is int) {
      return valor.toDouble();
    }
    if (valor is String && valor.trim().isNotEmpty) {
      return double.tryParse(valor);
    }
    return null;
  }

  // Funcionalidad de la función: Convierte un mapa JSON de kardex_incidencias en un IncidenciaModelo.
  factory IncidenciaModelo.fromJson(Map<String, dynamic> json) {
    String? fechaEdicionLeida;
    if (json['fecha_edicion'] != null) {
      fechaEdicionLeida = json['fecha_edicion'].toString();
    }

    return IncidenciaModelo(
      id: _leerEntero(json['id']),
      idKardex: _leerEntero(json['id_kardex']),
      idTipoIncidencia: _leerEntero(json['id_tipo_incidencia']),
      nombreTipoIncidencia: (json['nombre_tipo_incidencia'] ?? '').toString(),
      observaciones: (json['observaciones'] ?? '').toString(),
      foto: (json['foto'] ?? '').toString(),
      latitud: _leerDecimalOpcional(json['latitud']),
      longitud: _leerDecimalOpcional(json['longitud']),
      idUsuario: _leerEntero(json['id_usuario']),
      nombreUsuario: (json['nombre_usuario'] ?? '').toString(),
      fechaRegistro: (json['fecha_registro'] ?? '').toString(),
      fechaEdicion: fechaEdicionLeida,
    );
  }

  // Funcionalidad de la función: Convierte la instancia de IncidenciaModelo a un mapa JSON para enviar al API.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_kardex': idKardex,
      'id_tipo_incidencia': idTipoIncidencia,
      'nombre_tipo_incidencia': nombreTipoIncidencia,
      'observaciones': observaciones,
      'foto': foto,
      'latitud': latitud,
      'longitud': longitud,
      'id_usuario': idUsuario,
      'nombre_usuario': nombreUsuario,
      'fecha_registro': fechaRegistro,
      'fecha_edicion': fechaEdicion,
    };
  }
}

class TipoIncidenciaModelo {
  final int id;
  final String nombre;
  final String descripcion;

  const TipoIncidenciaModelo({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  // Funcionalidad de la función: Convierte un mapa JSON del catálogo tipos_incidencia en un TipoIncidenciaModelo.
  factory TipoIncidenciaModelo.fromJson(Map<String, dynamic> json) {
    int idLeido = 0;
    if (json['id'] is int) {
      idLeido = json['id'] as int;
    } else if (json['id'] is String) {
      idLeido = int.tryParse(json['id'] as String) ?? 0;
    }

    return TipoIncidenciaModelo(
      id: idLeido,
      nombre: (json['nombre'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
    );
  }
}

class IncidenciaHistorialModelo {
  final int id;
  final int idKardex;
  final String folioKardex;
  final String estatusKardex;
  final String anden;
  final String nombreCliente;
  final int idTipoIncidencia;
  final String nombreTipoIncidencia;
  final String observaciones;
  final String foto;
  final double? latitud;
  final double? longitud;
  final int idUsuario;
  final String nombreUsuario;
  final String fechaRegistro;
  final String? fechaEdicion;

  const IncidenciaHistorialModelo({
    required this.id,
    required this.idKardex,
    required this.folioKardex,
    required this.estatusKardex,
    required this.anden,
    required this.nombreCliente,
    required this.idTipoIncidencia,
    required this.nombreTipoIncidencia,
    required this.observaciones,
    required this.foto,
    required this.latitud,
    required this.longitud,
    required this.idUsuario,
    required this.nombreUsuario,
    required this.fechaRegistro,
    required this.fechaEdicion,
  });

  // Funcionalidad de la función: Convierte de forma segura un valor dinámico a entero para el historial.
  static int _leerEntero(dynamic valor) {
    if (valor is int) {
      return valor;
    }
    if (valor is String) {
      return int.tryParse(valor) ?? 0;
    }
    return 0;
  }

  // Funcionalidad de la función: Convierte de forma segura un valor dinámico a decimal opcional para el historial.
  static double? _leerDecimalOpcional(dynamic valor) {
    if (valor == null) {
      return null;
    }
    if (valor is double) {
      return valor;
    }
    if (valor is int) {
      return valor.toDouble();
    }
    if (valor is String && valor.trim().isNotEmpty) {
      return double.tryParse(valor);
    }
    return null;
  }

  // Funcionalidad de la función: Convierte una fila JSON de /api/incidencias en un IncidenciaHistorialModelo.
  factory IncidenciaHistorialModelo.fromJson(Map<String, dynamic> json) {
    String? fechaEdicionLeida;
    if (json['fecha_edicion'] != null) {
      fechaEdicionLeida = json['fecha_edicion'].toString();
    }

    return IncidenciaHistorialModelo(
      id: _leerEntero(json['id']),
      idKardex: _leerEntero(json['id_kardex']),
      folioKardex: (json['folio_kardex'] ?? '').toString(),
      estatusKardex: (json['estatus_kardex'] ?? '').toString(),
      anden: (json['anden'] ?? '').toString(),
      nombreCliente: (json['nombre_cliente'] ?? '').toString(),
      idTipoIncidencia: _leerEntero(json['id_tipo_incidencia']),
      nombreTipoIncidencia: (json['nombre_tipo_incidencia'] ?? '').toString(),
      observaciones: (json['observaciones'] ?? '').toString(),
      foto: (json['foto'] ?? '').toString(),
      latitud: _leerDecimalOpcional(json['latitud']),
      longitud: _leerDecimalOpcional(json['longitud']),
      idUsuario: _leerEntero(json['id_usuario']),
      nombreUsuario: (json['nombre_usuario'] ?? '').toString(),
      fechaRegistro: (json['fecha_registro'] ?? '').toString(),
      fechaEdicion: fechaEdicionLeida,
    );
  }
}
