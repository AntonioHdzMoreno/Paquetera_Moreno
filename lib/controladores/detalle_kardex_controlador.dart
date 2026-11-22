import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/kardex_controlador.dart';
import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';
import 'package:paqueteria_moreno/servicios/camara_servicio.dart';
import 'package:paqueteria_moreno/servicios/notificacion_servicio.dart';
import 'package:paqueteria_moreno/servicios/ubicacion_servicio.dart';

class DetalleKardexControlador extends GetxController {
  static const List<String> opcionesEstatus = [
    'Pendiente',
    'Recibido',
    'Con incidencia',
    'Liberado',
  ];

  final ApiServicio _apiServicio = Get.find<ApiServicio>();
  final UbicacionServicio _ubicacionServicio = Get.find<UbicacionServicio>();
  final CamaraServicio _camaraServicio = Get.find<CamaraServicio>();

  final TextEditingController observacionesControlador =
      TextEditingController();
  final TextEditingController observacionesIncidenciaControlador =
      TextEditingController();

  final Rx<KardexModelo?> kardexActual = Rx<KardexModelo?>(null);
  final RxString estatusSeleccionado = 'Pendiente'.obs;
  final RxnDouble latitudCapturada = RxnDouble();
  final RxnDouble longitudCapturada = RxnDouble();
  final RxString rutaFotoEvidencia = ''.obs;

  final RxBool capturandoUbicacion = false.obs;
  final RxBool capturandoFoto = false.obs;
  final RxBool guardandoActualizacion = false.obs;
  final RxBool guardandoIncidencia = false.obs;

  final RxList<TipoIncidenciaModelo> tiposIncidencia =
      <TipoIncidenciaModelo>[].obs;
  final RxnInt idTipoIncidenciaSeleccionado = RxnInt();

  // Funcionalidad de la función: Inicializa el detalle con el movimiento recibido por argumentos y carga catálogos.
  @override
  void onInit() {
    super.onInit();

    if (Get.arguments is KardexModelo) {
      final KardexModelo movimiento = Get.arguments as KardexModelo;
      _aplicarDatosKardex(movimiento);
    }

    cargarTiposIncidencia();
  }

  // Funcionalidad de la función: Libera los controladores de texto de la pantalla al cerrar el detalle.
  @override
  void onClose() {
    observacionesControlador.dispose();
    observacionesIncidenciaControlador.dispose();
    super.onClose();
  }

  // Funcionalidad de la función: Rellena los campos reactivos y de texto con los datos actuales de un KardexModelo.
  void _aplicarDatosKardex(KardexModelo movimiento) {
    kardexActual.value = movimiento;
    estatusSeleccionado.value = movimiento.estatus;
    latitudCapturada.value = movimiento.latitud;
    longitudCapturada.value = movimiento.longitud;
    rutaFotoEvidencia.value = movimiento.fotoUrl;
    observacionesControlador.text = movimiento.observaciones;
  }

  // Funcionalidad de la función: Quita el prefijo técnico Exception: para mostrar mensajes claros al operador.
  String _limpiarMensajeError(Object error) {
    final String texto = error.toString();
    if (texto.startsWith('Exception: ')) {
      return texto.substring(11);
    }
    return texto;
  }

  // Funcionalidad de la función: Muestra un aviso visual uniforme en la parte inferior de la pantalla.
  void _mostrarAviso({
    required String titulo,
    required String mensaje,
    bool esError = false,
    Widget? botonPrincipal,
  }) {
    Color colorFondo = TemaConfig.colorTextoPrincipal;
    if (esError) {
      colorFondo = TemaConfig.colorPrimario;
    }

    Get.snackbar(
      titulo,
      mensaje,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: colorFondo,
      colorText: TemaConfig.colorBlanco,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
      mainButton: botonPrincipal is TextButton ? botonPrincipal : null,
    );
  }

  // Funcionalidad de la función: Refresca la lista del Menú si el controlador del menú sigue activo en memoria.
  Future<void> _sincronizarListaMenu() async {
    if (Get.isRegistered<KardexControlador>()) {
      final KardexControlador menuControlador = Get.find<KardexControlador>();
      await menuControlador.recargarKardex();
    }
  }

  // Funcionalidad de la función: Carga el catálogo de tipos de incidencia desde el API con un respaldo por defecto.
  Future<void> cargarTiposIncidencia() async {
    try {
      final List<TipoIncidenciaModelo> catalogo =
          await _apiServicio.obtenerTiposIncidencia();
      if (catalogo.isNotEmpty) {
        tiposIncidencia.assignAll(catalogo);
        idTipoIncidenciaSeleccionado.value = catalogo[0].id;
        return;
      }
    } catch (_) {
      // Si el catálogo no responde, usamos la lista base para no bloquear el formulario.
    }

    const List<TipoIncidenciaModelo> respaldo = [
      TipoIncidenciaModelo(
        id: 1,
        nombre: 'Daño físico',
        descripcion: 'Golpe o rotura visible',
      ),
      TipoIncidenciaModelo(
        id: 2,
        nombre: 'Faltante',
        descripcion: 'Unidades incompletas',
      ),
      TipoIncidenciaModelo(
        id: 3,
        nombre: 'Sello roto',
        descripcion: 'Sello de seguridad alterado',
      ),
      TipoIncidenciaModelo(
        id: 4,
        nombre: 'Etiqueta ilegible',
        descripcion: 'Guía o código dañado',
      ),
    ];

    tiposIncidencia.assignAll(respaldo);
    idTipoIncidenciaSeleccionado.value = respaldo[0].id;
  }

  // Funcionalidad de la función: Actualiza el estatus elegido por el operador antes de guardar.
  void cambiarEstatus(String nuevoEstatus) {
    estatusSeleccionado.value = nuevoEstatus;
  }

  // Funcionalidad de la función: Actualiza el tipo de incidencia elegido en el selector desplegable.
  void cambiarTipoIncidencia(int? nuevoId) {
    idTipoIncidenciaSeleccionado.value = nuevoId;
  }

  // Funcionalidad de la función: Solicita permisos y obtiene las coordenadas GPS actuales del andén o patio.
  Future<void> capturarUbicacion() async {
    capturandoUbicacion.value = true;

    try {
      final CoordenadasUbicacion coordenadas =
          await _ubicacionServicio.obtenerUbicacionActual();
      latitudCapturada.value = coordenadas.latitud;
      longitudCapturada.value = coordenadas.longitud;

      _mostrarAviso(
        titulo: 'Ubicación capturada',
        mensaje:
            'Lat: ${coordenadas.latitud.toStringAsFixed(6)}, Lng: ${coordenadas.longitud.toStringAsFixed(6)}',
      );
    } catch (error) {
      final String mensaje = _limpiarMensajeError(error);
      TextButton? botonAjustes;

      if (mensaje.contains('ajustes')) {
        botonAjustes = TextButton(
          onPressed: _ubicacionServicio.abrirAjustesPermisos,
          child: const Text(
            'AJUSTES',
            style: TextStyle(
              color: TemaConfig.colorBlanco,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }

      _mostrarAviso(
        titulo: 'Ubicación no disponible',
        mensaje: mensaje,
        esError: true,
        botonPrincipal: botonAjustes,
      );
    } finally {
      capturandoUbicacion.value = false;
    }
  }

  // Funcionalidad de la función: Abre la cámara del dispositivo para tomar una foto de evidencia del movimiento.
  Future<void> tomarFotoEvidencia() async {
    capturandoFoto.value = true;

    try {
      final String? ruta = await _camaraServicio.tomarFotoEvidencia();
      if (ruta != null && ruta.isNotEmpty) {
        rutaFotoEvidencia.value = ruta;
        _mostrarAviso(
          titulo: 'Foto capturada',
          mensaje: 'La evidencia fotográfica quedó lista para guardar.',
        );
      }
    } catch (error) {
      final String mensaje = _limpiarMensajeError(error);
      TextButton? botonAjustes;

      if (mensaje.contains('ajustes')) {
        botonAjustes = TextButton(
          onPressed: _camaraServicio.abrirAjustesPermisos,
          child: const Text(
            'AJUSTES',
            style: TextStyle(
              color: TemaConfig.colorBlanco,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }

      _mostrarAviso(
        titulo: 'Cámara no disponible',
        mensaje: mensaje,
        esError: true,
        botonPrincipal: botonAjustes,
      );
    } finally {
      capturandoFoto.value = false;
    }
  }

  // Funcionalidad de la función: Abre la galería del dispositivo para elegir una foto de evidencia existente.
  Future<void> seleccionarFotoGaleria() async {
    capturandoFoto.value = true;

    try {
      final String? ruta = await _camaraServicio.seleccionarFotoGaleria();
      if (ruta != null && ruta.isNotEmpty) {
        rutaFotoEvidencia.value = ruta;
        _mostrarAviso(
          titulo: 'Foto seleccionada',
          mensaje: 'Imagen cargada desde la galería para guardar.',
        );
      }
    } catch (error) {
      _mostrarAviso(
        titulo: 'Error al seleccionar foto',
        mensaje: _limpiarMensajeError(error),
        esError: true,
      );
    } finally {
      capturandoFoto.value = false;
    }
  }

  // Funcionalidad de la función: Guarda en el backend PHP los cambios de estatus, GPS, foto y observaciones del kardex.
  Future<void> guardarActualizacion() async {
    final KardexModelo? movimiento = kardexActual.value;
    if (movimiento == null) {
      return;
    }

    guardandoActualizacion.value = true;

    try {
      final KardexModelo actualizado = await _apiServicio.actualizarKardex(
        idKardex: movimiento.id,
        estatus: estatusSeleccionado.value,
        observaciones: observacionesControlador.text.trim(),
        latitud: latitudCapturada.value,
        longitud: longitudCapturada.value,
        fotoUrl: rutaFotoEvidencia.value,
      );

      _aplicarDatosKardex(actualizado);
      await _sincronizarListaMenu();

      _mostrarAviso(
        titulo: 'Actualización guardada',
        mensaje:
            'Folio ${actualizado.folio} actualizado a "${actualizado.estatus}".',
      );
    } catch (error) {
      _mostrarAviso(
        titulo: 'No se pudo guardar',
        mensaje: _limpiarMensajeError(error),
        esError: true,
      );
    } finally {
      guardandoActualizacion.value = false;
    }
  }

  // Funcionalidad de la función: Obtiene el nombre legible del tipo de incidencia seleccionado en el catálogo.
  String _obtenerNombreTipoIncidencia(int idTipo) {
    for (int i = 0; i < tiposIncidencia.length; i++) {
      if (tiposIncidencia[i].id == idTipo) {
        return tiposIncidencia[i].nombre;
      }
    }
    return 'Incidencia';
  }

  // Funcionalidad de la función: Registra una nueva incidencia ligada al movimiento usando el GPS y foto capturados.
  Future<void> registrarIncidencia() async {
    final KardexModelo? movimiento = kardexActual.value;
    final int? idTipo = idTipoIncidenciaSeleccionado.value;
    final String textoObservaciones =
        observacionesIncidenciaControlador.text.trim();

    if (movimiento == null) {
      return;
    }

    if (idTipo == null) {
      _mostrarAviso(
        titulo: 'Falta información',
        mensaje: 'Selecciona el tipo de incidencia.',
        esError: true,
      );
      return;
    }

    if (textoObservaciones.isEmpty) {
      _mostrarAviso(
        titulo: 'Falta información',
        mensaje: 'Escribe las observaciones de la incidencia encontrada.',
        esError: true,
      );
      return;
    }

    guardandoIncidencia.value = true;

    try {
      await _apiServicio.crearIncidencia(
        idKardex: movimiento.id,
        idTipoIncidencia: idTipo,
        observaciones: textoObservaciones,
        foto: rutaFotoEvidencia.value,
        latitud: latitudCapturada.value,
        longitud: longitudCapturada.value,
      );

      observacionesIncidenciaControlador.clear();

      final KardexModelo detalleActualizado =
          await _apiServicio.obtenerDetalleKardex(movimiento.id);
      _aplicarDatosKardex(detalleActualizado);
      await _sincronizarListaMenu();

      if (Get.isRegistered<NotificacionServicio>()) {
        final String nombreTipo = _obtenerNombreTipoIncidencia(idTipo);
        final NotificacionServicio notificacionServicio =
            Get.find<NotificacionServicio>();
        await notificacionServicio.mostrarNotificacionLocal(
          titulo: 'Incidencia reportada en ${detalleActualizado.folio}',
          cuerpo: '$nombreTipo · ${detalleActualizado.anden}: $textoObservaciones',
          payload: RutasConfig.incidencias,
        );
      }

      _mostrarAviso(
        titulo: 'Incidencia registrada',
        mensaje: 'El folio ${detalleActualizado.folio} se marcó Con incidencia.',
      );
    } catch (error) {
      _mostrarAviso(
        titulo: 'Error al registrar incidencia',
        mensaje: _limpiarMensajeError(error),
        esError: true,
      );
    } finally {
      guardandoIncidencia.value = false;
    }
  }
}
