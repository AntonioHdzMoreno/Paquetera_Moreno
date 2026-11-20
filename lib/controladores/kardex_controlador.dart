import 'package:get/get.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';

class KardexControlador extends GetxController {
  static const List<String> filtrosEstatus = [
    'Todas',
    'Pendiente',
    'Recibido',
    'Con incidencia',
    'Liberado',
  ];

  final ApiServicio _apiServicio = Get.find<ApiServicio>();

  final RxList<KardexModelo> listaKardex = <KardexModelo>[].obs;
  final RxBool cargando = false.obs;
  final RxString mensajeError = ''.obs;
  final RxString estatusSeleccionado = 'Todas'.obs;

  // Funcionalidad de la función: Carga automáticamente la lista del kardex al iniciar el controlador del Menú.
  @override
  void onInit() {
    super.onInit();
    cargarKardex();
  }

  // Funcionalidad de la función: Quita el prefijo técnico de una excepción para mostrar un mensaje limpio al operador.
  String _limpiarMensajeError(Object error) {
    final String texto = error.toString();
    if (texto.startsWith('Exception: ')) {
      return texto.substring(11);
    }
    return texto;
  }

  // Funcionalidad de la función: Consulta en el API los movimientos del kardex aplicando el filtro de estatus activo.
  Future<void> cargarKardex() async {
    cargando.value = true;
    mensajeError.value = '';

    try {
      final List<KardexModelo> resultados = await _apiServicio.obtenerKardex(
        estatus: estatusSeleccionado.value,
      );
      listaKardex.assignAll(resultados);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    } finally {
      cargando.value = false;
    }
  }

  // Funcionalidad de la función: Cambia el filtro de estatus seleccionado y vuelve a consultar el kardex en el servidor.
  Future<void> cambiarFiltroEstatus(String nuevoEstatus) async {
    if (nuevoEstatus == estatusSeleccionado.value) {
      return;
    }
    estatusSeleccionado.value = nuevoEstatus;
    await cargarKardex();
  }

  // Funcionalidad de la función: Recarga el listado del kardex cuando el operador desliza hacia abajo (pull-to-refresh).
  Future<void> recargarKardex() async {
    mensajeError.value = '';

    try {
      final List<KardexModelo> resultados = await _apiServicio.obtenerKardex(
        estatus: estatusSeleccionado.value,
      );
      listaKardex.assignAll(resultados);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
    }
  }
}
