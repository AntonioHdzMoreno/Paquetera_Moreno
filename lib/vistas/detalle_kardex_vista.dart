import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/detalle_kardex_controlador.dart';
import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';

class DetalleKardexVista extends StatelessWidget {
  const DetalleKardexVista({super.key});

  // Funcionalidad de la función: Devuelve el color del distintivo según el estatus del movimiento.
  Color _obtenerColorEstatus(String estatus) {
    if (estatus == 'Con incidencia') {
      return TemaConfig.colorPrimario;
    }
    if (estatus == 'Recibido') {
      return const Color(0xFF2E7D32);
    }
    if (estatus == 'Liberado') {
      return const Color(0xFF1565C0);
    }
    return TemaConfig.colorTextoPrincipal;
  }

  // Funcionalidad de la función: Construye una fila simple de etiqueta y valor dentro de la tarjeta de resumen.
  Widget _construirDatoFila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: TemaConfig.colorTextoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 14,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Funcionalidad de la función: Construye la tarjeta superior con los datos principales del movimiento del kardex.
  Widget _construirTarjetaResumen(KardexModelo item) {
    final Color colorEstatus = _obtenerColorEstatus(item.estatus);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.folio,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: TemaConfig.colorTextoPrincipal,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorEstatus,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    item.estatus,
                    style: const TextStyle(
                      color: TemaConfig.colorBlanco,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24, color: TemaConfig.colorBorde),
            _construirDatoFila('Cliente:', item.nombreCliente),
            _construirDatoFila('Sucursal:', item.nombreSucursal),
            _construirDatoFila(
              'Movimiento:',
              '${item.tipoMovimiento} · ${item.cantidad} ${item.nombreTipoUnidad}',
            ),
            _construirDatoFila('Andén:', item.anden),
            _construirDatoFila('Transporte:', item.transportista),
            _construirDatoFila('Operador:', item.nombreUsuario),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye el selector de estatus con botones grandes para piso de bodega.
  Widget _construirSelectorEstatus(DetalleKardexControlador controlador) {
    final String actual = controlador.estatusSeleccionado.value;
    final List<Widget> opciones = [];

    for (int i = 0; i < DetalleKardexControlador.opcionesEstatus.length; i++) {
      final String estatus = DetalleKardexControlador.opcionesEstatus[i];
      final bool estaSeleccionado = estatus == actual;

      Color colorFondo = TemaConfig.colorBlanco;
      Color colorTexto = TemaConfig.colorTextoPrincipal;
      Color colorBorde = TemaConfig.colorBorde;

      if (estaSeleccionado) {
        colorFondo = TemaConfig.colorPrimario;
        colorTexto = TemaConfig.colorBlanco;
        colorBorde = TemaConfig.colorPrimario;
      }

      opciones.add(
        Semantics(
          button: true,
          selected: estaSeleccionado,
          label: 'Seleccionar estatus $estatus',
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              controlador.cambiarEstatus(estatus);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colorFondo,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorBorde, width: 1.5),
              ),
              child: Text(
                estatus,
                style: TextStyle(
                  color: colorTexto,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: opciones,
    );
  }

  // Funcionalidad de la función: Construye la sección de captura y visualización de coordenadas GPS.
  Widget _construirSeccionUbicacion(DetalleKardexControlador controlador) {
    final double? latitud = controlador.latitudCapturada.value;
    final double? longitud = controlador.longitudCapturada.value;
    final bool estaCargando = controlador.capturandoUbicacion.value;

    String textoCoordenadas = 'Aún no se ha capturado ubicación GPS.';
    if (latitud != null && longitud != null) {
      textoCoordenadas =
          'Latitud: ${latitud.toStringAsFixed(6)}\nLongitud: ${longitud.toStringAsFixed(6)}';
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.location_on, color: TemaConfig.colorPrimario),
                SizedBox(width: 8),
                Text(
                  'Ubicación (Andén / Patio)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: TemaConfig.colorBlanco,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: TemaConfig.colorBorde),
              ),
              child: Text(
                textoCoordenadas,
                style: const TextStyle(
                  fontSize: 14,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Capturar ubicación GPS del andén o patio',
              child: OutlinedButton.icon(
                onPressed: estaCargando ? null : controlador.capturarUbicacion,
                icon: estaCargando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: TemaConfig.colorPrimario,
                        ),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  estaCargando
                      ? 'OBTENIENDO UBICACIÓN...'
                      : 'CAPTURAR UBICACIÓN (ANDÉN/PATIO)',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Muestra la miniatura de la foto capturada si existe en el dispositivo o su referencia guardada.
  Widget _construirVistaPreviaFoto(String rutaFoto) {
    if (rutaFoto.trim().isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: TemaConfig.colorBlanco,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: TemaConfig.colorBorde),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.photo_camera_outlined,
              size: 36,
              color: TemaConfig.colorTextoSecundario,
            ),
            SizedBox(height: 8),
            Text(
              'Sin foto de evidencia capturada.',
              style: TextStyle(
                fontSize: 14,
                color: TemaConfig.colorTextoSecundario,
              ),
            ),
          ],
        ),
      );
    }

    final bool esUrlHttp =
        rutaFoto.startsWith('http://') || rutaFoto.startsWith('https://');

    if (esUrlHttp) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          rutaFoto,
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
        ),
      );
    }

    if (!kIsWeb) {
      final File archivoLocal = File(rutaFoto);
      if (archivoLocal.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            archivoLocal,
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TemaConfig.colorBlanco,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: TemaConfig.colorBorde),
      ),
      child: Row(
        children: [
          const Icon(Icons.image_outlined, color: TemaConfig.colorPrimario),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Evidencia registrada: $rutaFoto',
              style: const TextStyle(
                fontSize: 13,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Funcionalidad de la función: Construye la sección de cámara y galería para adjuntar foto de evidencia.
  Widget _construirSeccionFoto(DetalleKardexControlador controlador) {
    final String rutaFoto = controlador.rutaFotoEvidencia.value;
    final bool estaCapturando = controlador.capturandoFoto.value;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.camera_alt, color: TemaConfig.colorPrimario),
                SizedBox(width: 8),
                Text(
                  'Foto de evidencia',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _construirVistaPreviaFoto(rutaFoto),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Tomar foto de evidencia con la cámara',
              child: OutlinedButton.icon(
                onPressed:
                    estaCapturando ? null : controlador.tomarFotoEvidencia,
                icon: const Icon(Icons.photo_camera),
                label: const Text('TOMAR FOTO DE EVIDENCIA'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed:
                    estaCapturando ? null : controlador.seleccionarFotoGaleria,
                icon: const Icon(
                  Icons.photo_library_outlined,
                  color: TemaConfig.colorTextoPrincipal,
                ),
                label: const Text(
                  'Elegir imagen desde galería',
                  style: TextStyle(
                    color: TemaConfig.colorTextoPrincipal,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la lista de incidencias existentes y el formulario para agregar una nueva.
  Widget _construirSeccionIncidencias(
    DetalleKardexControlador controlador,
    KardexModelo item,
  ) {
    final List<Widget> tarjetasIncidencias = [];

    for (int i = 0; i < item.incidencias.length; i++) {
      final IncidenciaModelo inc = item.incidencias[i];
      tarjetasIncidencias.add(
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: TemaConfig.colorBlanco,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: TemaConfig.colorPrimario),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                inc.nombreTipoIncidencia,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: TemaConfig.colorPrimario,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                inc.observaciones,
                style: const TextStyle(
                  fontSize: 14,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Reportó: ${inc.nombreUsuario}',
                style: const TextStyle(
                  fontSize: 12,
                  color: TemaConfig.colorTextoSecundario,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final List<DropdownMenuItem<int>> opcionesCatalogo = [];
    for (int i = 0; i < controlador.tiposIncidencia.length; i++) {
      final TipoIncidenciaModelo tipo = controlador.tiposIncidencia[i];
      opcionesCatalogo.add(
        DropdownMenuItem<int>(
          value: tipo.id,
          child: Text(tipo.nombre),
        ),
      );
    }

    final bool guardando = controlador.guardandoIncidencia.value;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: TemaConfig.colorPrimario,
                ),
                const SizedBox(width: 8),
                Text(
                  'Incidencias (${item.incidencias.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (tarjetasIncidencias.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'No hay incidencias registradas para este folio.',
                  style: TextStyle(
                    fontSize: 14,
                    color: TemaConfig.colorTextoSecundario,
                  ),
                ),
              )
            else
              Column(children: tarjetasIncidencias),
            const Divider(height: 24, color: TemaConfig.colorBorde),
            const Text(
              'Registrar nueva incidencia',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              initialValue: controlador.idTipoIncidenciaSeleccionado.value,
              decoration: const InputDecoration(
                labelText: 'Tipo de incidencia',
              ),
              items: opcionesCatalogo,
              onChanged: controlador.cambiarTipoIncidencia,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controlador.observacionesIncidenciaControlador,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Detalle de la incidencia',
                hintText: 'Ej. Tarima golpeada en esquina superior...',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: guardando ? null : controlador.registrarIncidencia,
              icon: guardando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: TemaConfig.colorPrimario,
                      ),
                    )
                  : const Icon(Icons.report_problem_outlined),
              label: Text(
                guardando ? 'REGISTRANDO...' : 'REGISTRAR INCIDENCIA',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la pantalla completa de detalle, evidencias e incidencias del kardex.
  @override
  Widget build(BuildContext context) {
    final DetalleKardexControlador controlador =
        Get.find<DetalleKardexControlador>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle y Evidencia'),
      ),
      body: SafeArea(
        child: Obx(() {
          final KardexModelo? item = controlador.kardexActual.value;

          if (item == null) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se recibió información del movimiento seleccionado.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: TemaConfig.colorTextoSecundario,
                  ),
                ),
              ),
            );
          }

          final bool guardando = controlador.guardandoActualizacion.value;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _construirTarjetaResumen(item),
                const SizedBox(height: 16),
                const Text(
                  'Estatus del movimiento',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
                const SizedBox(height: 10),
                _construirSelectorEstatus(controlador),
                const SizedBox(height: 16),
                TextField(
                  controller: controlador.observacionesControlador,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Observaciones de revisión',
                    hintText: 'Notas del operador en andén o patio...',
                  ),
                ),
                const SizedBox(height: 16),
                _construirSeccionUbicacion(controlador),
                const SizedBox(height: 16),
                _construirSeccionFoto(controlador),
                const SizedBox(height: 20),
                Semantics(
                  button: true,
                  label: 'Guardar actualización del movimiento',
                  child: ElevatedButton.icon(
                    onPressed:
                        guardando ? null : controlador.guardarActualizacion,
                    icon: guardando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: TemaConfig.colorBlanco,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      guardando
                          ? 'GUARDANDO CAMBIOS...'
                          : 'GUARDAR ACTUALIZACIÓN',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _construirSeccionIncidencias(controlador, item),
                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }
}
