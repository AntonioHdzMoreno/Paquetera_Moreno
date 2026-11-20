import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';

class KardexModelo {
  final int id;
  final String folio;
  final int idCliente;
  final String nombreCliente;
  final int idSucursal;
  final String nombreSucursal;
  final String tipoMovimiento;
  final int idTipoUnidad;
  final String nombreTipoUnidad;
  final int cantidad;
  final String transportista;
  final String anden;
  final String estatus;
  final double? latitud;
  final double? longitud;
  final String fotoUrl;
  final String observaciones;
  final int idUsuario;
  final String nombreUsuario;
  final int totalIncidencias;
  final List<IncidenciaModelo> incidencias;
  final String fechaRegistro;
  final String fechaActualizacion;

  const KardexModelo({
    required this.id,
    required this.folio,
    required this.idCliente,
    required this.nombreCliente,
    required this.idSucursal,
    required this.nombreSucursal,
    required this.tipoMovimiento,
    required this.idTipoUnidad,
    required this.nombreTipoUnidad,
    required this.cantidad,
    required this.transportista,
    required this.anden,
    required this.estatus,
    required this.latitud,
    required this.longitud,
    required this.fotoUrl,
    required this.observaciones,
    required this.idUsuario,
    required this.nombreUsuario,
    required this.totalIncidencias,
    required this.incidencias,
    required this.fechaRegistro,
    required this.fechaActualizacion,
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

  // Funcionalidad de la función: Convierte un mapa JSON del kardex y su lista de incidencias en un KardexModelo.
  factory KardexModelo.fromJson(Map<String, dynamic> json) {
    final List<IncidenciaModelo> listaIncidencias = [];

    if (json['incidencias'] is List<dynamic>) {
      final List<dynamic> listaCruda = json['incidencias'] as List<dynamic>;
      for (int i = 0; i < listaCruda.length; i++) {
        if (listaCruda[i] is Map<String, dynamic>) {
          final Map<String, dynamic> mapaIncidencia =
              listaCruda[i] as Map<String, dynamic>;
          listaIncidencias.add(IncidenciaModelo.fromJson(mapaIncidencia));
        }
      }
    }

    int conteoIncidencias = listaIncidencias.length;
    if (json['total_incidencias'] is int) {
      conteoIncidencias = json['total_incidencias'] as int;
    }

    return KardexModelo(
      id: _leerEntero(json['id']),
      folio: (json['folio'] ?? '').toString(),
      idCliente: _leerEntero(json['id_cliente']),
      nombreCliente: (json['nombre_cliente'] ?? '').toString(),
      idSucursal: _leerEntero(json['id_sucursal']),
      nombreSucursal: (json['nombre_sucursal'] ?? '').toString(),
      tipoMovimiento: (json['tipo_movimiento'] ?? 'Entrada').toString(),
      idTipoUnidad: _leerEntero(json['id_tipo_unidad']),
      nombreTipoUnidad: (json['nombre_tipo_unidad'] ?? '').toString(),
      cantidad: _leerEntero(json['cantidad']),
      transportista: (json['transportista'] ?? '').toString(),
      anden: (json['anden'] ?? '').toString(),
      estatus: (json['estatus'] ?? 'Pendiente').toString(),
      latitud: _leerDecimalOpcional(json['latitud']),
      longitud: _leerDecimalOpcional(json['longitud']),
      fotoUrl: (json['foto_url'] ?? '').toString(),
      observaciones: (json['observaciones'] ?? '').toString(),
      idUsuario: _leerEntero(json['id_usuario']),
      nombreUsuario: (json['nombre_usuario'] ?? '').toString(),
      totalIncidencias: conteoIncidencias,
      incidencias: listaIncidencias,
      fechaRegistro: (json['fecha_registro'] ?? '').toString(),
      fechaActualizacion: (json['fecha_actualizacion'] ?? '').toString(),
    );
  }

  // Funcionalidad de la función: Convierte el KardexModelo y sus incidencias a un mapa JSON.
  Map<String, dynamic> toJson() {
    final List<Map<String, dynamic>> incidenciasJson = [];
    for (int i = 0; i < incidencias.length; i++) {
      incidenciasJson.add(incidencias[i].toJson());
    }

    return {
      'id': id,
      'folio': folio,
      'id_cliente': idCliente,
      'nombre_cliente': nombreCliente,
      'id_sucursal': idSucursal,
      'nombre_sucursal': nombreSucursal,
      'tipo_movimiento': tipoMovimiento,
      'id_tipo_unidad': idTipoUnidad,
      'nombre_tipo_unidad': nombreTipoUnidad,
      'cantidad': cantidad,
      'transportista': transportista,
      'anden': anden,
      'estatus': estatus,
      'latitud': latitud,
      'longitud': longitud,
      'foto_url': fotoUrl,
      'observaciones': observaciones,
      'id_usuario': idUsuario,
      'nombre_usuario': nombreUsuario,
      'total_incidencias': totalIncidencias,
      'incidencias': incidenciasJson,
      'fecha_registro': fechaRegistro,
      'fecha_actualizacion': fechaActualizacion,
    };
  }
}
