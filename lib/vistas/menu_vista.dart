import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/kardex_controlador.dart';
import 'package:paqueteria_moreno/controladores/sesion_controlador.dart';
import 'package:paqueteria_moreno/modelos/kardex_modelo.dart';
import 'package:paqueteria_moreno/modelos/usuario_modelo.dart';
import 'package:paqueteria_moreno/servicios/descarga_apk_servicio.dart';
import 'package:paqueteria_moreno/vistas/widgets/menu_lateral.dart';

class MenuVista extends StatelessWidget {
  const MenuVista({super.key});

  // Funcionalidad de la función: Muestra un diálogo de confirmación antes de cerrar la sesión del operador.
  void _confirmarCerrarSesion(SesionControlador sesionControlador) {
    Get.defaultDialog(
      title: 'Cerrar sesión',
      middleText: '¿Seguro que deseas salir de Paquetería Moreno?',
      textConfirm: 'Sí, salir',
      textCancel: 'Cancelar',
      confirmTextColor: TemaConfig.colorBlanco,
      buttonColor: TemaConfig.colorPrimario,
      cancelTextColor: TemaConfig.colorTextoPrincipal,
      onConfirm: () {
        Get.back();
        sesionControlador.cerrarSesion();
      },
    );
  }

  // Funcionalidad de la función: Navega a la pantalla de detalle y evidencias enviando el movimiento seleccionado.
  void _abrirDetalleKardex(KardexModelo item) {
    Get.toNamed(
      RutasConfig.detalleKardex,
      arguments: item,
    );
  }

  // Funcionalidad de la función: Devuelve el color de fondo del distintivo según el estatus del movimiento.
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

  // Funcionalidad de la función: Dispara la descarga directa del APK Android desde Hostinger.
  Future<void> _descargarApkAndroid() async {
    await DescargaApkServicio.descargarApk();
  }

  // Funcionalidad de la función: Muestra un aviso compacto solo en Web invitando a descargar la app Android.
  Widget _construirBannerMovilWeb() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF3E0),
        border: Border(
          bottom: BorderSide(color: TemaConfig.colorPrimario),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.smartphone_rounded,
            color: TemaConfig.colorPrimario,
            size: 20,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Esta app está pensada para móviles; algunos tamaños o funciones pueden variar en Web.',
              style: TextStyle(
                fontSize: 12,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: _descargarApkAndroid,
            icon: const Icon(Icons.download, size: 16),
            label: const Text('APK'),
          ),
        ],
      ),
    );
  }

  // Funcionalidad de la función: Construye la barra compacta superior con los datos del operador autenticado.
  Widget _construirEncabezadoOperador(SesionControlador sesionControlador) {
    final UsuarioModelo? usuario = sesionControlador.usuarioActual.value;

    String nombreOperador = 'Operador';
    String detalleSucursal = 'Paquetería Moreno';

    if (usuario != null) {
      nombreOperador = usuario.nombre;
      detalleSucursal = '${usuario.nombreRol} · ${usuario.nombreSucursal}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: TemaConfig.colorFondoSuave,
        border: Border(
          bottom: BorderSide(color: TemaConfig.colorBorde),
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: TemaConfig.colorPrimario,
            child: Icon(
              Icons.person,
              color: TemaConfig.colorBlanco,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombreOperador,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
                Text(
                  detalleSucursal,
                  style: const TextStyle(
                    fontSize: 13,
                    color: TemaConfig.colorTextoSecundario,
                  ),
                ),
              ],
            ),
          ),
          if (AmbienteConfig.esDesarrollo())
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: TemaConfig.colorTextoPrincipal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'DEV',
                style: TextStyle(
                  color: TemaConfig.colorBlanco,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Funcionalidad de la función: Construye la barra horizontal de filtros rápidos por estatus del kardex.
  Widget _construirBarraFiltros(KardexControlador kardexControlador) {
    final String seleccionado = kardexControlador.estatusSeleccionado.value;
    final List<Widget> botonesFiltro = [];

    for (int i = 0; i < KardexControlador.filtrosEstatus.length; i++) {
      final String estatus = KardexControlador.filtrosEstatus[i];
      final bool estaActivo = estatus == seleccionado;

      Color colorFondo = TemaConfig.colorBlanco;
      Color colorTexto = TemaConfig.colorTextoPrincipal;
      Color colorBorde = TemaConfig.colorBorde;

      if (estaActivo) {
        colorFondo = TemaConfig.colorPrimario;
        colorTexto = TemaConfig.colorBlanco;
        colorBorde = TemaConfig.colorPrimario;
      }

      botonesFiltro.add(
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Semantics(
            button: true,
            selected: estaActivo,
            label: 'Filtrar kardex por estatus $estatus',
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                kardexControlador.cambiarFiltroEstatus(estatus);
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorFondo,
                  borderRadius: BorderRadius.circular(24),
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
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: botonesFiltro),
    );
  }

  // Funcionalidad de la función: Construye la barra con el contador dinámico de movimientos según el filtro activo.
  Widget _construirBarraContador(KardexControlador kardexControlador) {
    final int total = kardexControlador.listaKardex.length;
    final String filtro = kardexControlador.estatusSeleccionado.value;
    String etiqueta = 'movimientos';
    if (total == 1) {
      etiqueta = 'movimiento';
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
                '$etiqueta en "$filtro"',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: TemaConfig.colorPrimario,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 36),
              ),
              onPressed: () {
                Get.offAllNamed(RutasConfig.capturarMercancia);
              },
              icon: const Icon(Icons.add_box_outlined, size: 18),
              label: const Text(
                'Capturar',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la tarjeta visual de un movimiento individual del kardex.
  Widget _construirTarjetaKardex(KardexModelo item) {
    final Color colorEstatus = _obtenerColorEstatus(item.estatus);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label: 'Movimiento folio ${item.folio}, estatus ${item.estatus}',
        child: Card(
          margin: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              _abrirDetalleKardex(item);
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
                          item.folio,
                          style: const TextStyle(
                            fontSize: 18,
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
                  const SizedBox(height: 10),
                  Text(
                    item.nombreCliente,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: TemaConfig.colorTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: TemaConfig.colorTextoSecundario,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${item.tipoMovimiento} · ${item.cantidad} ${item.nombreTipoUnidad}',
                          style: const TextStyle(
                            fontSize: 14,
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
                        Icons.local_shipping_outlined,
                        size: 18,
                        color: TemaConfig.colorTextoSecundario,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${item.anden} · ${item.transportista}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: TemaConfig.colorTextoSecundario,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.totalIncidencias > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: TemaConfig.colorBlanco,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: TemaConfig.colorPrimario),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: TemaConfig.colorPrimario,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Incidencias registradas: ${item.totalIncidencias}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: TemaConfig.colorPrimario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la vista de error con opción de reintentar la carga del kardex.
  Widget _construirEstadoError(KardexControlador kardexControlador) {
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
            const Text(
              'No se pudo cargar el kardex',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              kardexControlador.mensajeError.value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: TemaConfig.colorTextoSecundario,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: kardexControlador.cargarKardex,
              icon: const Icon(Icons.refresh),
              label: const Text('REINTENTAR'),
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye la vista cuando no existen movimientos para el filtro seleccionado.
  Widget _construirEstadoVacio(KardexControlador kardexControlador) {
    final String filtro = kardexControlador.estatusSeleccionado.value;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 56,
              color: TemaConfig.colorTextoSecundario,
            ),
            const SizedBox(height: 12),
            Text(
              'Sin movimientos en "$filtro"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: TemaConfig.colorTextoPrincipal,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Desliza hacia abajo o cambia el filtro para ver otros registros del kardex.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: TemaConfig.colorTextoSecundario,
              ),
            ),
            if (filtro != 'Todas') ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  kardexControlador.cambiarFiltroEstatus('Todas');
                },
                child: const Text('VER TODAS'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Selecciona qué estado visual mostrar (carga, error, vacío o lista de tarjetas).
  Widget _construirContenidoLista(KardexControlador kardexControlador) {
    if (kardexControlador.cargando.value) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: TemaConfig.colorPrimario),
            SizedBox(height: 12),
            Text(
              'Cargando movimientos del kardex...',
              style: TextStyle(
                fontSize: 15,
                color: TemaConfig.colorTextoSecundario,
              ),
            ),
          ],
        ),
      );
    }

    if (kardexControlador.mensajeError.value.isNotEmpty) {
      return _construirEstadoError(kardexControlador);
    }

    if (kardexControlador.listaKardex.isEmpty) {
      return RefreshIndicator(
        color: TemaConfig.colorPrimario,
        onRefresh: kardexControlador.recargarKardex,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            _construirEstadoVacio(kardexControlador),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: TemaConfig.colorPrimario,
      onRefresh: kardexControlador.recargarKardex,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: kardexControlador.listaKardex.length,
        itemBuilder: (BuildContext context, int indice) {
          final KardexModelo item = kardexControlador.listaKardex[indice];
          return _construirTarjetaKardex(item);
        },
      ),
    );
  }

  // Funcionalidad de la función: Construye la pantalla principal del Menú con filtros y listado del Kardex.
  @override
  Widget build(BuildContext context) {
    final SesionControlador sesionControlador = Get.find<SesionControlador>();
    final KardexControlador kardexControlador = Get.find<KardexControlador>();

    return Scaffold(
      drawer: const MenuLateral(rutaActual: RutasConfig.menu),
      appBar: AppBar(
        title: const Text('Kardex'),
        actions: [
          IconButton(
            tooltip: 'Actualizar kardex',
            onPressed: kardexControlador.cargarKardex,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () {
              _confirmarCerrarSesion(sesionControlador);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (kIsWeb) _construirBannerMovilWeb(),
            Obx(() {
              return _construirEncabezadoOperador(sesionControlador);
            }),
            Obx(() {
              return _construirBarraFiltros(kardexControlador);
            }),
            Obx(() {
              return _construirBarraContador(kardexControlador);
            }),
            Expanded(
              child: Obx(() {
                return _construirContenidoLista(kardexControlador);
              }),
            ),
          ],
        ),
      ),
    );
  }
}
