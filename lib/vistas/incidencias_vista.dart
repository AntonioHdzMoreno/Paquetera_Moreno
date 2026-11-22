import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/incidencias_controlador.dart';
import 'package:paqueteria_moreno/modelos/incidencia_modelo.dart';
import 'package:paqueteria_moreno/vistas/widgets/menu_lateral.dart';

class IncidenciasVista extends StatelessWidget {
  const IncidenciasVista({super.key});

  // Funcionalidad de la función: Formatea una fecha ISO del backend a un texto corto legible (DD/MM/YYYY HH:mm).
  String _formatearFechaCorta(String fechaIso) {
    final DateTime? fecha = DateTime.tryParse(fechaIso);
    if (fecha == null) {
      return fechaIso;
    }

    final DateTime local = fecha.toLocal();
    final String dia = local.day.toString().padLeft(2, '0');
    final String mes = local.month.toString().padLeft(2, '0');
    final String anio = local.year.toString();
    final String hora = local.hour.toString().padLeft(2, '0');
    final String minuto = local.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio $hora:$minuto';
  }

  // Funcionalidad de la función: Construye la barra horizontal de filtros rápidos por tipo de incidencia.
  Widget _construirBarraFiltros(IncidenciasControlador controlador) {
    final int idActivo = controlador.idTipoSeleccionado.value;
    final List<Widget> botones = [];

    botones.add(
      _construirBotonFiltro(
        titulo: 'Todas',
        estaActivo: idActivo == 0,
        alPresionar: () {
          controlador.cambiarFiltroTipo(0);
        },
      ),
    );

    for (int i = 0; i < controlador.tiposIncidencia.length; i++) {
      final TipoIncidenciaModelo tipo = controlador.tiposIncidencia[i];
      botones.add(
        _construirBotonFiltro(
          titulo: tipo.nombre,
          estaActivo: idActivo == tipo.id,
          alPresionar: () {
            controlador.cambiarFiltroTipo(tipo.id);
          },
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: botones),
    );
  }

  // Funcionalidad de la función: Construye un chip individual con área táctil mínima de 48dp.
  Widget _construirBotonFiltro({
    required String titulo,
    required bool estaActivo,
    required VoidCallback alPresionar,
  }) {
    Color colorFondo = TemaConfig.colorBlanco;
    Color colorTexto = TemaConfig.colorTextoPrincipal;
    Color colorBorde = TemaConfig.colorBorde;

    if (estaActivo) {
      colorFondo = TemaConfig.colorPrimario;
      colorTexto = TemaConfig.colorBlanco;
      colorBorde = TemaConfig.colorPrimario;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: alPresionar,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorBorde, width: 1.5),
          ),
          child: Text(
            titulo,
            style: TextStyle(
              color: colorTexto,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la franja con el contador dinámico de incidencias mostradas.
  Widget _construirBarraContador(IncidenciasControlador controlador) {
    final int total = controlador.listaIncidencias.length;
    final String nombreFiltro = controlador.obtenerNombreFiltroActivo();
    String etiqueta = 'incidencias';
    if (total == 1) {
      etiqueta = 'incidencia';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: TemaConfig.colorFondoSuave,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: TemaConfig.colorBorde),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: TemaConfig.colorPrimario,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '$total',
                style: const TextStyle(
                  color: TemaConfig.colorBlanco,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$etiqueta en "$nombreFiltro"',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la tarjeta compacta de una incidencia del historial.
  Widget _construirTarjetaIncidencia(
    IncidenciaHistorialModelo incidencia,
    IncidenciasControlador controlador,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label:
            'Incidencia ${incidencia.nombreTipoIncidencia} en folio ${incidencia.folioKardex}',
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              controlador.abrirDetalleDeIncidencia(incidencia);
            },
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
                          incidencia.folioKardex,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: TemaConfig.colorTextoPrincipal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: TemaConfig.colorPrimario,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          incidencia.nombreTipoIncidencia,
                          style: const TextStyle(
                            color: TemaConfig.colorBlanco,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    incidencia.observaciones,
                    style: const TextStyle(
                      fontSize: 14,
                      color: TemaConfig.colorTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.business_outlined,
                        size: 16,
                        color: TemaConfig.colorTextoSecundario,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${incidencia.nombreCliente} · ${incidencia.anden}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: TemaConfig.colorTextoSecundario,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 16,
                        color: TemaConfig.colorTextoSecundario,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${incidencia.nombreUsuario} · ${_formatearFechaCorta(incidencia.fechaRegistro)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: TemaConfig.colorTextoSecundario,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Funcionalidad de la función: Selecciona el estado visual de la lista (carga, error, vacío o tarjetas).
  Widget _construirContenido(IncidenciasControlador controlador) {
    if (controlador.cargando.value) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: TemaConfig.colorPrimario),
            SizedBox(height: 12),
            Text(
              'Cargando últimas incidencias...',
              style: TextStyle(color: TemaConfig.colorTextoSecundario),
            ),
          ],
        ),
      );
    }

    if (controlador.mensajeError.value.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 56,
                color: TemaConfig.colorPrimario,
              ),
              const SizedBox(height: 12),
              Text(
                controlador.mensajeError.value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: controlador.cargarTodo,
                icon: const Icon(Icons.refresh),
                label: const Text('REINTENTAR'),
              ),
            ],
          ),
        ),
      );
    }

    if (controlador.listaIncidencias.isEmpty) {
      return RefreshIndicator(
        color: TemaConfig.colorPrimario,
        onRefresh: controlador.recargarIncidencias,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 90),
            Icon(
              Icons.check_circle_outline,
              size: 56,
              color: TemaConfig.colorTextoSecundario,
            ),
            SizedBox(height: 12),
            Text(
              'Sin incidencias registradas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
            SizedBox(height: 6),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Desliza hacia abajo o cambia el filtro para consultar otros tipos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: TemaConfig.colorTextoSecundario,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: TemaConfig.colorPrimario,
      onRefresh: controlador.recargarIncidencias,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: controlador.listaIncidencias.length,
        itemBuilder: (BuildContext context, int indice) {
          final IncidenciaHistorialModelo inc =
              controlador.listaIncidencias[indice];
          return _construirTarjetaIncidencia(inc, controlador);
        },
      ),
    );
  }

  // Funcionalidad de la función: Construye la pantalla completa del historial de incidencias.
  @override
  Widget build(BuildContext context) {
    final IncidenciasControlador controlador =
        Get.find<IncidenciasControlador>();

    return Scaffold(
      drawer: const MenuLateral(rutaActual: RutasConfig.incidencias),
      appBar: AppBar(
        title: const Text('Incidencias'),
        actions: [
          IconButton(
            tooltip: 'Actualizar incidencias',
            onPressed: controlador.cargarTodo,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Obx(() {
              return _construirBarraFiltros(controlador);
            }),
            Obx(() {
              return _construirBarraContador(controlador);
            }),
            Expanded(
              child: Obx(() {
                return _construirContenido(controlador);
              }),
            ),
          ],
        ),
      ),
    );
  }
}
