import 'dart:async';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/request/request.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/modelos/catalogo_modelo.dart';
import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/servicios/almacenamiento_servicio.dart';

class ApiServicio extends GetConnect {
  final AlmacenamientoServicio _almacenamientoServicio;

  ApiServicio(this._almacenamientoServicio);

  // Funcionalidad de la función: Configura la URL base, timeouts y modificadores globales de GetConnect.
  @override
  void onInit() {
    super.onInit();
    httpClient.baseUrl = AmbienteConfig.urlBaseApi;
    httpClient.timeout = const Duration(seconds: 10);
    httpClient.defaultContentType = 'application/json';

    httpClient.addRequestModifier<dynamic>(_agregarTokenAPeticion);
    httpClient.addResponseModifier<dynamic>(_revisarRespuestaNoAutorizada);
  }

  // Funcionalidad de la función: Agrega el encabezado Authorization Bearer a cada petición si existe token.
  FutureOr<Request<dynamic>> _agregarTokenAPeticion(
    Request<dynamic> request,
  ) async {
    final String? token = await _almacenamientoServicio.obtenerToken();
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    return request;
  }

  // Funcionalidad de la función: Detecta respuestas 401 en rutas protegidas para limpiar la sesión y volver al Login.
  FutureOr<dynamic> _revisarRespuestaNoAutorizada(
    Request<dynamic> request,
    Response<dynamic> response,
  ) async {
    final bool esRutaLogin = request.url.path.endsWith('/login');

    if (response.statusCode == 401 && !esRutaLogin) {
      await _almacenamientoServicio.eliminarToken();
      if (Get.currentRoute != RutasConfig.login) {
        Get.offAllNamed(RutasConfig.login);
      }
    }

    return response;
  }

  // Funcionalidad de la función: Extrae un mensaje de error legible para el usuario desde la respuesta de GetConnect.
  String _obtenerMensajeError(Response<dynamic> respuesta) {
    if (respuesta.body is Map<String, dynamic>) {
      final Map<String, dynamic> cuerpo = respuesta.body as Map<String, dynamic>;
      if (cuerpo['mensaje'] is String && (cuerpo['mensaje'] as String).isNotEmpty) {
        return cuerpo['mensaje'] as String;
      }
    }

    if (respuesta.statusCode == null) {
      return 'No se pudo conectar con el servidor. Verifica que el backend esté activo.';
    }
    if (respuesta.statusCode == 401) {
      return 'Sesión inválida o credenciales incorrectas.';
    }
    if (respuesta.statusCode == 404) {
      return 'No se encontró el recurso solicitado en el servidor.';
    }
    if (respuesta.statusCode != null && respuesta.statusCode! >= 500) {
      return 'Ocurrió un error en el servidor. Intenta nuevamente.';
    }

    return 'Ocurrió un error al comunicarse con el servidor.';
  }

  // Funcionalidad de la función: Envía usuario y contraseña al endpoint /login y devuelve el cuerpo de respuesta.
  Future<Map<String, dynamic>> iniciarSesion({
    required String usuario,
    required String contrasena,
  }) async {
    try {
      final Response<dynamic> respuesta = await post(
        '/login',
        {
          'user': usuario.trim(),
          'password': contrasena.trim(),
        },
      );

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        return respuesta.body as Map<String, dynamic>;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al intentar iniciar sesión.');
    }
  }

  // Funcionalidad de la función: Consulta el perfil del usuario autenticado en el endpoint protegido /perfil.
  Future<Map<String, dynamic>> obtenerPerfil() async {
    try {
      final Response<dynamic> respuesta = await get('/perfil');

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        return respuesta.body as Map<String, dynamic>;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar el perfil.');
    }
  }

  // Funcionalidad de la función: Obtiene la lista de movimientos del kardex con filtro opcional por estatus.
  Future<List<KardexModelo>> obtenerKardex({String? estatus}) async {
    try {
      Map<String, dynamic>? parametrosConsulta;
      if (estatus != null && estatus.trim().isNotEmpty && estatus != 'Todas') {
        parametrosConsulta = {'estatus': estatus};
      }

      final Response<dynamic> respuesta = await get(
        '/kardex',
        query: parametrosConsulta,
      );

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo = respuesta.body as Map<String, dynamic>;
        final List<KardexModelo> listaKardex = [];

        if (cuerpo['kardex'] is List<dynamic>) {
          final List<dynamic> listaCruda = cuerpo['kardex'] as List<dynamic>;
          for (int i = 0; i < listaCruda.length; i++) {
            if (listaCruda[i] is Map<String, dynamic>) {
              final Map<String, dynamic> fila =
                  listaCruda[i] as Map<String, dynamic>;
              listaKardex.add(KardexModelo.fromJson(fila));
            }
          }
        }

        return listaKardex;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar el kardex.');
    }
  }

  // Funcionalidad de la función: Consulta el detalle actualizado de un movimiento del kardex junto con sus incidencias.
  Future<KardexModelo> obtenerDetalleKardex(int idKardex) async {
    try {
      final Response<dynamic> respuesta = await get('/kardex/$idKardex');

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        if (cuerpo['kardex'] is Map<String, dynamic>) {
          return KardexModelo.fromJson(
            cuerpo['kardex'] as Map<String, dynamic>,
          );
        }
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar el detalle del kardex.');
    }
  }

  // Funcionalidad de la función: Envía los cambios de estatus, observaciones, GPS y foto para actualizar un kardex.
  Future<KardexModelo> actualizarKardex({
    required int idKardex,
    required String estatus,
    required String observaciones,
    double? latitud,
    double? longitud,
    String? fotoUrl,
  }) async {
    try {
      final Map<String, dynamic> datosEnviar = {
        'estatus': estatus,
        'observaciones': observaciones,
        'latitud': latitud,
        'longitud': longitud,
        'foto_url': fotoUrl ?? '',
      };

      final Response<dynamic> respuesta = await patch(
        '/kardex/$idKardex',
        datosEnviar,
      );

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        if (cuerpo['kardex'] is Map<String, dynamic>) {
          return KardexModelo.fromJson(
            cuerpo['kardex'] as Map<String, dynamic>,
          );
        }
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al actualizar el kardex.');
    }
  }

  // Funcionalidad de la función: Obtiene el catálogo de tipos de incidencia desde el endpoint /catalogos.
  Future<List<TipoIncidenciaModelo>> obtenerTiposIncidencia() async {
    try {
      final Response<dynamic> respuesta = await get('/catalogos');

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        final List<TipoIncidenciaModelo> listaTipos = [];

        if (cuerpo['tipos_incidencia'] is List<dynamic>) {
          final List<dynamic> listaCruda =
              cuerpo['tipos_incidencia'] as List<dynamic>;
          for (int i = 0; i < listaCruda.length; i++) {
            if (listaCruda[i] is Map<String, dynamic>) {
              listaTipos.add(
                TipoIncidenciaModelo.fromJson(
                  listaCruda[i] as Map<String, dynamic>,
                ),
              );
            }
          }
        }

        return listaTipos;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar los tipos de incidencia.');
    }
  }

  // Funcionalidad de la función: Registra una nueva incidencia ligada a un movimiento del kardex.
  Future<List<IncidenciaModelo>> crearIncidencia({
    required int idKardex,
    required int idTipoIncidencia,
    required String observaciones,
    String foto = '',
    double? latitud,
    double? longitud,
  }) async {
    try {
      final Map<String, dynamic> datosEnviar = {
        'id_tipo_incidencia': idTipoIncidencia,
        'observaciones': observaciones,
        'foto': foto,
        'latitud': latitud,
        'longitud': longitud,
      };

      final Response<dynamic> respuesta = await post(
        '/kardex/$idKardex/incidencias',
        datosEnviar,
      );

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        final List<IncidenciaModelo> listaIncidencias = [];

        if (cuerpo['incidencias'] is List<dynamic>) {
          final List<dynamic> listaCruda =
              cuerpo['incidencias'] as List<dynamic>;
          for (int i = 0; i < listaCruda.length; i++) {
            if (listaCruda[i] is Map<String, dynamic>) {
              listaIncidencias.add(
                IncidenciaModelo.fromJson(
                  listaCruda[i] as Map<String, dynamic>,
                ),
              );
            }
          }
        }

        return listaIncidencias;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al registrar la incidencia.');
    }
  }

  // Funcionalidad de la función: Obtiene clientes, tipos de unidad y tipos de incidencia desde /catalogos.
  Future<CatalogosCapturaModelo> obtenerCatalogosCaptura() async {
    try {
      final Response<dynamic> respuesta = await get('/catalogos');

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;

        final List<ClienteModelo> clientes = [];
        if (cuerpo['clientes'] is List<dynamic>) {
          final List<dynamic> crudo = cuerpo['clientes'] as List<dynamic>;
          for (int i = 0; i < crudo.length; i++) {
            if (crudo[i] is Map<String, dynamic>) {
              clientes.add(
                ClienteModelo.fromJson(crudo[i] as Map<String, dynamic>),
              );
            }
          }
        }

        final List<TipoUnidadModelo> tiposUnidad = [];
        if (cuerpo['tipo_unidad'] is List<dynamic>) {
          final List<dynamic> crudo = cuerpo['tipo_unidad'] as List<dynamic>;
          for (int i = 0; i < crudo.length; i++) {
            if (crudo[i] is Map<String, dynamic>) {
              tiposUnidad.add(
                TipoUnidadModelo.fromJson(crudo[i] as Map<String, dynamic>),
              );
            }
          }
        }

        final List<TipoIncidenciaModelo> tiposIncidencia = [];
        if (cuerpo['tipos_incidencia'] is List<dynamic>) {
          final List<dynamic> crudo =
              cuerpo['tipos_incidencia'] as List<dynamic>;
          for (int i = 0; i < crudo.length; i++) {
            if (crudo[i] is Map<String, dynamic>) {
              tiposIncidencia.add(
                TipoIncidenciaModelo.fromJson(crudo[i] as Map<String, dynamic>),
              );
            }
          }
        }

        return CatalogosCapturaModelo(
          clientes: clientes,
          tiposUnidad: tiposUnidad,
          tiposIncidencia: tiposIncidencia,
        );
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar los catálogos.');
    }
  }

  // Funcionalidad de la función: Envía una nueva caja, tarima o paquete al endpoint POST /kardex.
  Future<KardexModelo> crearKardex({
    required String folio,
    required int idCliente,
    required int idTipoUnidad,
    required int cantidad,
    required String tipoMovimiento,
    required String anden,
    required String transportista,
    String observaciones = '',
  }) async {
    try {
      final Map<String, dynamic> datosEnviar = {
        'folio': folio.trim(),
        'id_cliente': idCliente,
        'id_tipo_unidad': idTipoUnidad,
        'cantidad': cantidad,
        'tipo_movimiento': tipoMovimiento,
        'anden': anden.trim(),
        'transportista': transportista.trim(),
        'observaciones': observaciones.trim(),
      };

      final Response<dynamic> respuesta = await post('/kardex', datosEnviar);

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        if (cuerpo['kardex'] is Map<String, dynamic>) {
          return KardexModelo.fromJson(
            cuerpo['kardex'] as Map<String, dynamic>,
          );
        }
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al registrar la mercancía.');
    }
  }

  // Funcionalidad de la función: Obtiene el historial general de incidencias con filtro opcional por tipo.
  Future<List<IncidenciaHistorialModelo>> obtenerIncidencias({
    int? idTipoIncidencia,
  }) async {
    try {
      Map<String, dynamic>? parametrosConsulta;
      if (idTipoIncidencia != null && idTipoIncidencia > 0) {
        parametrosConsulta = {'id_tipo_incidencia': idTipoIncidencia.toString()};
      }

      final Response<dynamic> respuesta = await get(
        '/incidencias',
        query: parametrosConsulta,
      );

      if (respuesta.isOk && respuesta.body is Map<String, dynamic>) {
        final Map<String, dynamic> cuerpo =
            respuesta.body as Map<String, dynamic>;
        final List<IncidenciaHistorialModelo> lista = [];

        if (cuerpo['incidencias'] is List<dynamic>) {
          final List<dynamic> crudo = cuerpo['incidencias'] as List<dynamic>;
          for (int i = 0; i < crudo.length; i++) {
            if (crudo[i] is Map<String, dynamic>) {
              lista.add(
                IncidenciaHistorialModelo.fromJson(
                  crudo[i] as Map<String, dynamic>,
                ),
              );
            }
          }
        }

        return lista;
      }

      throw Exception(_obtenerMensajeError(respuesta));
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('Error inesperado al consultar el historial de incidencias.');
    }
  }
}
