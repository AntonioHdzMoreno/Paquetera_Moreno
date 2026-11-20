import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';

class ClienteModelo {
  final int id;
  final String nombre;
  final String direccion;

  const ClienteModelo({
    required this.id,
    required this.nombre,
    required this.direccion,
  });

  // Funcionalidad de la función: Convierte un mapa JSON del catálogo clientes en un ClienteModelo.
  factory ClienteModelo.fromJson(Map<String, dynamic> json) {
    int idLeido = 0;
    if (json['id'] is int) {
      idLeido = json['id'] as int;
    } else if (json['id'] is String) {
      idLeido = int.tryParse(json['id'] as String) ?? 0;
    }

    return ClienteModelo(
      id: idLeido,
      nombre: (json['nombre'] ?? '').toString(),
      direccion: (json['direccion'] ?? '').toString(),
    );
  }
}

class TipoUnidadModelo {
  final int id;
  final String nombre;
  final String descripcion;

  const TipoUnidadModelo({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  // Funcionalidad de la función: Convierte un mapa JSON del catálogo tipo_unidad en un TipoUnidadModelo.
  factory TipoUnidadModelo.fromJson(Map<String, dynamic> json) {
    int idLeido = 0;
    if (json['id'] is int) {
      idLeido = json['id'] as int;
    } else if (json['id'] is String) {
      idLeido = int.tryParse(json['id'] as String) ?? 0;
    }

    return TipoUnidadModelo(
      id: idLeido,
      nombre: (json['nombre'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
    );
  }
}

class CatalogosCapturaModelo {
  final List<ClienteModelo> clientes;
  final List<TipoUnidadModelo> tiposUnidad;
  final List<TipoIncidenciaModelo> tiposIncidencia;

  const CatalogosCapturaModelo({
    required this.clientes,
    required this.tiposUnidad,
    required this.tiposIncidencia,
  });
}
