import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/modelos/catalogo_modelo.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';

class CapturarMercanciaControlador extends GetxController {
  static const List<String> tiposMovimiento = ['Entrada', 'Salida'];

  final ApiServicio _apiServicio = Get.find<ApiServicio>();

  final GlobalKey<FormState> formularioClave = GlobalKey<FormState>();
  final TextEditingController folioControlador = TextEditingController();
  final TextEditingController cantidadControlador =
      TextEditingController(text: '1');
  final TextEditingController andenControlador = TextEditingController();
  final TextEditingController transportistaControlador =
      TextEditingController();
  final TextEditingController observacionesControlador =
      TextEditingController();

  final RxList<ClienteModelo> clientes = <ClienteModelo>[].obs;
  final RxList<TipoUnidadModelo> tiposUnidad = <TipoUnidadModelo>[].obs;

  final RxnInt idClienteSeleccionado = RxnInt();
  final RxnInt idTipoUnidadSeleccionado = RxnInt();
  final RxString tipoMovimientoSeleccionado = 'Entrada'.obs;

  final RxBool cargandoCatalogos = false.obs;
  final RxBool guardando = false.obs;
  final RxString mensajeError = ''.obs;

  // Funcionalidad de la función: Carga los catálogos de clientes y tipos de unidad al abrir la pantalla de captura.
  @override
  void onInit() {
    super.onInit();
    cargarCatalogos();
  }

  // Funcionalidad de la función: Libera todos los controladores de texto al cerrar la pantalla de captura.
  @override
  void onClose() {
    folioControlador.dispose();
    cantidadControlador.dispose();
    andenControlador.dispose();
    transportistaControlador.dispose();
    observacionesControlador.dispose();
    super.onClose();
  }

  // Funcionalidad de la función: Limpia el prefijo técnico Exception: de un error para mostrarlo al operador.
  String _limpiarMensajeError(Object error) {
    final String texto = error.toString();
    if (texto.startsWith('Exception: ')) {
      return texto.substring(11);
    }
    return texto;
  }

  // Funcionalidad de la función: Consulta clientes y tipos de unidad desde el backend PHP para llenar los selectores.
  Future<void> cargarCatalogos() async {
    cargandoCatalogos.value = true;
    mensajeError.value = '';

    try {
      final CatalogosCapturaModelo catalogos =
          await _apiServicio.obtenerCatalogosCaptura();

      clientes.assignAll(catalogos.clientes);
      tiposUnidad.assignAll(catalogos.tiposUnidad);

      if (clientes.isNotEmpty) {
        idClienteSeleccionado.value = clientes[0].id;
      }
      if (tiposUnidad.isNotEmpty) {
        idTipoUnidadSeleccionado.value = tiposUnidad[0].id;
      }
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    } finally {
      cargandoCatalogos.value = false;
    }
  }

  // Funcionalidad de la función: Coloca en el campo de folio el código leído por el escáner de cámara.
  void asignarFolioEscaneado(String codigo) {
    final String codigoLimpio = codigo.trim();
    if (codigoLimpio.isEmpty) {
      return;
    }

    folioControlador.text = codigoLimpio;
    Get.snackbar(
      'Código escaneado',
      'Folio cargado: $codigoLimpio',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: TemaConfig.colorTextoPrincipal,
      colorText: TemaConfig.colorBlanco,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  // Funcionalidad de la función: Cambia el tipo de movimiento entre Entrada y Salida.
  void cambiarTipoMovimiento(String nuevoTipo) {
    tipoMovimientoSeleccionado.value = nuevoTipo;
  }

  // Funcionalidad de la función: Cambia el cliente seleccionado en el formulario de captura.
  void cambiarCliente(int? nuevoId) {
    idClienteSeleccionado.value = nuevoId;
  }

  // Funcionalidad de la función: Cambia el tipo de unidad seleccionado (Paquete, Caja, Tarima, Sobre).
  void cambiarTipoUnidad(int? nuevoId) {
    idTipoUnidadSeleccionado.value = nuevoId;
  }

  // Funcionalidad de la función: Limpia los campos variables tras guardar para facilitar el escaneo consecutivo.
  void limpiarFormularioParaSiguienteCaptura() {
    folioControlador.clear();
    cantidadControlador.text = '1';
    observacionesControlador.clear();
  }

  // Funcionalidad de la función: Valida el formulario y registra la nueva mercancía en el kardex mediante POST /kardex.
  Future<void> guardarMercancia() async {
    final FormState? estadoFormulario = formularioClave.currentState;
    if (estadoFormulario == null || !estadoFormulario.validate()) {
      return;
    }

    final int? idCliente = idClienteSeleccionado.value;
    final int? idTipoUnidad = idTipoUnidadSeleccionado.value;
    final int cantidad = int.tryParse(cantidadControlador.text.trim()) ?? 0;

    if (idCliente == null || idTipoUnidad == null) {
      Get.snackbar(
        'Faltan catálogos',
        'Selecciona cliente y tipo de unidad antes de guardar.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorPrimario,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    guardando.value = true;

    try {
      final KardexModelo nuevoMovimiento = await _apiServicio.crearKardex(
        folio: folioControlador.text.trim(),
        idCliente: idCliente,
        idTipoUnidad: idTipoUnidad,
        cantidad: cantidad,
        tipoMovimiento: tipoMovimientoSeleccionado.value,
        anden: andenControlador.text.trim(),
        transportista: transportistaControlador.text.trim(),
        observaciones: observacionesControlador.text.trim(),
      );

      limpiarFormularioParaSiguienteCaptura();

      Get.snackbar(
        'Mercancía guardada',
        'Folio ${nuevoMovimiento.folio} dado de alta en Kardex.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorTextoPrincipal,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
        mainButton: TextButton(
          onPressed: () {
            Get.offAllNamed(RutasConfig.menu);
          },
          child: const Text(
            'VER KARDEX',
            style: TextStyle(
              color: TemaConfig.colorBlanco,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    } catch (error) {
      Get.snackbar(
        'No se pudo guardar',
        _limpiarMensajeError(error),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorPrimario,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      guardando.value = false;
    }
  }
}
