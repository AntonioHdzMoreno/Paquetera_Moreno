import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/capturar_mercancia_controlador.dart';
import 'package:paqueteria_moreno/modelos/catalogo_modelo.dart';
import 'package:paqueteria_moreno/vistas/widgets/menu_lateral.dart';

class CapturarMercanciaVista extends StatelessWidget {
  const CapturarMercanciaVista({super.key});

  // Funcionalidad de la función: Abre la vista de escáner de cámara y devuelve el primer código detectado.
  Future<void> _abrirEscanerCodigo(
    BuildContext context,
    CapturarMercanciaControlador controlador,
  ) async {
    final String? codigoLeido = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext _) {
          return const _EscanerCodigoVista();
        },
      ),
    );

    if (codigoLeido != null && codigoLeido.isNotEmpty) {
      controlador.asignarFolioEscaneado(codigoLeido);
    }
  }

  // Funcionalidad de la función: Valida que un campo de texto obligatorio no esté vacío.
  String? _validarCampoObligatorio(String? valor, String nombreCampo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingresa $nombreCampo.';
    }
    return null;
  }

  // Funcionalidad de la función: Valida que la cantidad ingresada sea un entero mayor a cero.
  String? _validarCantidad(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingresa la cantidad.';
    }
    final int? numero = int.tryParse(valor.trim());
    if (numero == null || numero <= 0) {
      return 'La cantidad debe ser mayor a 0.';
    }
    return null;
  }

  // Funcionalidad de la función: Construye los botones grandes para elegir Entrada o Salida.
  Widget _construirSelectorMovimiento(
    CapturarMercanciaControlador controlador,
  ) {
    final String actual = controlador.tipoMovimientoSeleccionado.value;
    final List<Widget> botones = [];

    for (int i = 0; i < CapturarMercanciaControlador.tiposMovimiento.length; i++) {
      final String tipo = CapturarMercanciaControlador.tiposMovimiento[i];
      final bool estaActivo = tipo == actual;

      Color colorFondo = TemaConfig.colorBlanco;
      Color colorTexto = TemaConfig.colorTextoPrincipal;
      Color colorBorde = TemaConfig.colorBorde;

      if (estaActivo) {
        colorFondo = TemaConfig.colorPrimario;
        colorTexto = TemaConfig.colorBlanco;
        colorBorde = TemaConfig.colorPrimario;
      }

      botones.add(
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == 0 ? 8 : 0),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                controlador.cambiarTipoMovimiento(tipo);
              },
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorFondo,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colorBorde, width: 1.5),
                ),
                child: Text(
                  tipo,
                  style: TextStyle(
                    color: colorTexto,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(children: botones);
  }

  // Funcionalidad de la función: Construye la tarjeta superior con botón de escáner y campo editable de folio.
  Widget _construirTarjetaEscaneo(
    BuildContext context,
    CapturarMercanciaControlador controlador,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.qr_code_scanner, color: TemaConfig.colorPrimario),
                SizedBox(width: 8),
                Text(
                  'Identificación de caja o tarima',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: 'Escanear código de barras o QR con la cámara',
              child: ElevatedButton.icon(
                onPressed: () {
                  _abrirEscanerCodigo(context, controlador);
                },
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('ESCANEAR CÓDIGO DE BARRAS / QR'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controlador.folioControlador,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Folio / Guía (escaneado o manual)',
                hintText: 'Ej. PM-2026-0205',
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
              validator: (String? valor) {
                return _validarCampoObligatorio(valor, 'el folio o guía');
              },
            ),
          ],
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye el formulario completo para dar de alta mercancía en el kardex.
  @override
  Widget build(BuildContext context) {
    final CapturarMercanciaControlador controlador =
        Get.find<CapturarMercanciaControlador>();

    return Scaffold(
      drawer: const MenuLateral(rutaActual: RutasConfig.capturarMercancia),
      appBar: AppBar(
        title: const Text('Capturar Mercancías'),
        actions: [
          IconButton(
            tooltip: 'Recargar catálogos',
            onPressed: controlador.cargarCatalogos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controlador.cargandoCatalogos.value) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: TemaConfig.colorPrimario),
                  SizedBox(height: 12),
                  Text(
                    'Cargando catálogos de bodega...',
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
                      onPressed: controlador.cargarCatalogos,
                      icon: const Icon(Icons.refresh),
                      label: const Text('REINTENTAR'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<DropdownMenuItem<int>> opcionesClientes = [];
          for (int i = 0; i < controlador.clientes.length; i++) {
            final ClienteModelo cliente = controlador.clientes[i];
            opcionesClientes.add(
              DropdownMenuItem<int>(
                value: cliente.id,
                child: Text(cliente.nombre),
              ),
            );
          }

          final List<DropdownMenuItem<int>> opcionesUnidad = [];
          for (int i = 0; i < controlador.tiposUnidad.length; i++) {
            final TipoUnidadModelo unidad = controlador.tiposUnidad[i];
            opcionesUnidad.add(
              DropdownMenuItem<int>(
                value: unidad.id,
                child: Text(unidad.nombre),
              ),
            );
          }

          final bool guardando = controlador.guardando.value;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: controlador.formularioClave,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _construirTarjetaEscaneo(context, controlador),
                  const SizedBox(height: 16),
                  const Text(
                    'Tipo de movimiento',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: TemaConfig.colorTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _construirSelectorMovimiento(controlador),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: controlador.idClienteSeleccionado.value,
                    decoration: const InputDecoration(
                      labelText: 'Cliente',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                    items: opcionesClientes,
                    onChanged: controlador.cambiarCliente,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<int>(
                          initialValue:
                              controlador.idTipoUnidadSeleccionado.value,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de unidad',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          items: opcionesUnidad,
                          onChanged: controlador.cambiarTipoUnidad,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: controlador.cantidadControlador,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Cantidad',
                          ),
                          validator: _validarCantidad,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: controlador.andenControlador,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Andén o zona de patio',
                      hintText: 'Ej. Andén 04',
                      prefixIcon: Icon(Icons.warehouse_outlined),
                    ),
                    validator: (String? valor) {
                      return _validarCampoObligatorio(valor, 'el andén o zona');
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: controlador.transportistaControlador,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Transportista / Chofer',
                      hintText: 'Ej. Transportes Bajío',
                      prefixIcon: Icon(Icons.local_shipping_outlined),
                    ),
                    validator: (String? valor) {
                      return _validarCampoObligatorio(
                        valor,
                        'el transportista',
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: controlador.observacionesControlador,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Observaciones iniciales (opcional)',
                      hintText: 'Ej. Tarima flejada, sello intacto...',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    button: true,
                    label: 'Guardar nueva mercancía en el kardex',
                    child: ElevatedButton.icon(
                      onPressed: guardando ? null : controlador.guardarMercancia,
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
                        guardando ? 'GUARDANDO...' : 'GUARDAR EN KARDEX',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _EscanerCodigoVista extends StatefulWidget {
  const _EscanerCodigoVista();

  @override
  State<_EscanerCodigoVista> createState() {
    return _EscanerCodigoVistaState();
  }
}

class _EscanerCodigoVistaState extends State<_EscanerCodigoVista> {
  final MobileScannerController _escanerControlador = MobileScannerController();
  bool _yaDetecto = false;

  // Funcionalidad de la función: Libera la cámara del escáner al cerrar la pantalla.
  @override
  void dispose() {
    _escanerControlador.dispose();
    super.dispose();
  }

  // Funcionalidad de la función: Procesa el primer código de barras o QR detectado y regresa a la captura.
  void _alDetectarCodigo(BarcodeCapture captura) {
    if (_yaDetecto) {
      return;
    }

    for (int i = 0; i < captura.barcodes.length; i++) {
      final String? valor = captura.barcodes[i].rawValue;
      if (valor != null && valor.trim().isNotEmpty) {
        _yaDetecto = true;
        Navigator.of(context).pop(valor.trim());
        return;
      }
    }
  }

  // Funcionalidad de la función: Construye la vista de cámara con marco guía y linterna para leer etiquetas.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear etiqueta'),
        actions: [
          IconButton(
            tooltip: 'Encender o apagar linterna',
            onPressed: _escanerControlador.toggleTorch,
            icon: const Icon(Icons.flash_on),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _escanerControlador,
            onDetect: _alDetectarCodigo,
          ),
          Center(
            child: Container(
              width: 260,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(
                  color: TemaConfig.colorPrimario,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 36,
            child: Card(
              color: Color(0xCC111111),
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Apunta al código de barras o QR de la caja o tarima.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: TemaConfig.colorBlanco,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
