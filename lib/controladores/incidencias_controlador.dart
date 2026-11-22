import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';

class IncidenciasControlador extends GetxController {
  final ApiServicio _apiServicio = Get.find<ApiServicio>();

  final RxList<IncidenciaHistorialModelo> listaIncidencias =
      <IncidenciaHistorialModelo>[].obs;
  final RxList<TipoIncidenciaModelo> tiposIncidencia =
      <TipoIncidenciaModelo>[].obs;

  final RxInt idTipoSeleccionado = 0.obs;
  final RxBool cargando = false.obs;
  final RxString mensajeError = ''.obs;

  // Funcionalidad de la función: Carga los tipos de incidencia y el historial al abrir la pantalla.
  @override
  void onInit() {
    super.onInit();
    cargarTodo();
  }

  // Funcionalidad de la función: Limpia el prefijo técnico Exception: de los errores para mostrarlos al usuario.
  String _limpiarMensajeError(Object error) {
    final String texto = error.toString();
    if (texto.startsWith('Exception: ')) {
      return texto.substring(11);
    }
    return texto;
  }

  // Funcionalidad de la función: Carga el catálogo de filtros y las últimas incidencias desde el backend PHP.
  Future<void> cargarTodo() async {
    cargando.value = true;
    mensajeError.value = '';

    try {
      final List<TipoIncidenciaModelo> tipos =
          await _apiServicio.obtenerTiposIncidencia();
      tiposIncidencia.assignAll(tipos);

      final List<IncidenciaHistorialModelo> resultados =
          await _apiServicio.obtenerIncidencias(
        idTipoIncidencia:
            idTipoSeleccionado.value > 0 ? idTipoSeleccionado.value : null,
      );
      listaIncidencias.assignAll(resultados);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    } finally {
      cargando.value = false;
    }
  }

  // Funcionalidad de la función: Consulta el historial aplicando el filtro de tipo de incidencia seleccionado.
  Future<void> cargarIncidencias() async {
    cargando.value = true;
    mensajeError.value = '';

    try {
      final List<IncidenciaHistorialModelo> resultados =
          await _apiServicio.obtenerIncidencias(
        idTipoIncidencia:
            idTipoSeleccionado.value > 0 ? idTipoSeleccionado.value : null,
      );
      listaIncidencias.assignAll(resultados);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    } finally {
      cargando.value = false;
    }
  }

  // Funcionalidad de la función: Recarga el historial con pull-to-refresh sin ocultar la pantalla completa.
  Future<void> recargarIncidencias() async {
    mensajeError.value = '';

    try {
      final List<IncidenciaHistorialModelo> resultados =
          await _apiServicio.obtenerIncidencias(
        idTipoIncidencia:
            idTipoSeleccionado.value > 0 ? idTipoSeleccionado.value : null,
      );
      listaIncidencias.assignAll(resultados);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    }
  }

  // Funcionalidad de la función: Cambia el filtro de tipo de incidencia (0 = Todas) y vuelve a consultar.
  Future<void> cambiarFiltroTipo(int nuevoIdTipo) async {
    if (nuevoIdTipo == idTipoSeleccionado.value) {
      return;
    }
    idTipoSeleccionado.value = nuevoIdTipo;
    await cargarIncidencias();
  }

  // Funcionalidad de la función: Obtiene el nombre legible del filtro activo para mostrarlo en el contador.
  String obtenerNombreFiltroActivo() {
    if (idTipoSeleccionado.value == 0) {
      return 'Todas';
    }
    for (int i = 0; i < tiposIncidencia.length; i++) {
      if (tiposIncidencia[i].id == idTipoSeleccionado.value) {
        return tiposIncidencia[i].nombre;
      }
    }
    return 'Filtradas';
  }

  // Funcionalidad de la función: Abre el detalle del folio asociado al tocar una tarjeta de incidencia.
  Future<void> abrirDetalleDeIncidencia(
    IncidenciaHistorialModelo incidencia,
  ) async {
    try {
      final KardexModelo detalle =
          await _apiServicio.obtenerDetalleKardex(incidencia.idKardex);
      await Get.toNamed(
        RutasConfig.detalleKardex,
        arguments: detalle,
      );
      await recargarIncidencias();
    } catch (error) {
      Get.snackbar(
        'No se pudo abrir el folio',
        _limpiarMensajeError(error),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorPrimario,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
      );
    }
  }
}
