import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/sesion_controlador.dart';
import 'package:paqueteria_moreno/modelos/usuario_modelo.dart';
import 'package:paqueteria_moreno/servicios/descarga_apk_servicio.dart';
import 'package:paqueteria_moreno/servicios/notificacion_servicio.dart';

class MenuLateral extends StatelessWidget {
  static const String urlDescargaApk = DescargaApkServicio.urlApkProduccion;

  final String rutaActual;

  const MenuLateral({
    super.key,
    required this.rutaActual,
  });

  // Funcionalidad de la función: Navega a una sección principal cerrando el Drawer primero.
  void _irASeccion(String rutaDestino) {
    Get.back();
    if (rutaDestino == rutaActual) {
      return;
    }
    Get.offAllNamed(rutaDestino);
  }

  // Funcionalidad de la función: Dispara la descarga directa del APK Android en el navegador.
  Future<void> _abrirDescargaApk() async {
    final bool descargado = await DescargaApkServicio.descargarApk();

    if (!descargado) {
      Get.snackbar(
        'No se pudo abrir el enlace',
        'Copia la URL manualmente para descargar el APK.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorPrimario,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  // Funcionalidad de la función: Muestra el diálogo informativo en Web con enlace directo para descargar el APK Android.
  void _mostrarDialogoPushWeb() {
    Get.defaultDialog(
      title: 'Notificaciones Push (FCM)',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.android, color: TemaConfig.colorPrimario, size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Disponible en la app móvil Android',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Las notificaciones Push de Firebase están habilitadas únicamente en la app móvil Android (APK), junto con GPS, cámara y escáner nativo.',
            style: TextStyle(
              fontSize: 13,
              color: TemaConfig.colorTextoPrincipal,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Descarga directa del APK:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: TemaConfig.colorTextoSecundario,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: TemaConfig.colorFondoSuave,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: TemaConfig.colorBorde),
            ),
            child: const SelectableText(
              urlDescargaApk,
              style: TextStyle(
                fontSize: 12,
                color: TemaConfig.colorPrimario,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _abrirDescargaApk,
            icon: const Icon(Icons.download),
            label: const Text('DESCARGAR APK ANDROID'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: urlDescargaApk),
              );
              Get.snackbar(
                'Enlace copiado',
                'Ya puedes compartir o pegar el link de descarga del APK.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: TemaConfig.colorTextoPrincipal,
                colorText: TemaConfig.colorBlanco,
                margin: const EdgeInsets.all(16),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('COPIAR ENLACE'),
          ),
        ],
      ),
      textCancel: 'Cerrar',
      cancelTextColor: TemaConfig.colorTextoPrincipal,
    );
  }

  // Funcionalidad de la función: Muestra el estado de notificaciones Push, el token FCM para pruebas y un botón de prueba local.
  void _mostrarDialogoPush() {
    Get.back();

    if (kIsWeb) {
      _mostrarDialogoPushWeb();
      return;
    }

    if (!Get.isRegistered<NotificacionServicio>()) {
      return;
    }

    final NotificacionServicio notificacionServicio =
        Get.find<NotificacionServicio>();
    final String token = notificacionServicio.tokenFcm.value;
    final String estado = notificacionServicio.estadoPermiso.value;

    Get.defaultDialog(
      title: 'Notificaciones Push (FCM)',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Permiso: $estado',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: TemaConfig.colorTextoPrincipal,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Token FCM del dispositivo:',
            style: TextStyle(
              fontSize: 13,
              color: TemaConfig.colorTextoSecundario,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: TemaConfig.colorFondoSuave,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: TemaConfig.colorBorde),
            ),
            child: SelectableText(
              token.isEmpty ? 'Token aún no disponible.' : token,
              style: const TextStyle(fontSize: 11),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: token.isEmpty
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: token));
                    Get.snackbar(
                      'Token copiado',
                      'Pégalo en Firebase Console → Messaging para enviar un Push.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: TemaConfig.colorTextoPrincipal,
                      colorText: TemaConfig.colorBlanco,
                      margin: const EdgeInsets.all(16),
                    );
                  },
            icon: const Icon(Icons.copy),
            label: const Text('COPIAR TOKEN FCM'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              notificacionServicio.mostrarNotificacionLocal(
                titulo: 'Nueva recepción en Andén 02',
                cuerpo: 'Folio PM-2026-0999 listo para revisión.',
                payload: RutasConfig.menu,
              );
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('PROBAR ALERTA LOCAL'),
          ),
        ],
      ),
      textCancel: 'Cerrar',
      cancelTextColor: TemaConfig.colorTextoPrincipal,
    );
  }

  // Funcionalidad de la función: Muestra diálogo de confirmación antes de cerrar la sesión del operador.
  void _confirmarCerrarSesion(SesionControlador sesionControlador) {
    Get.back();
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

  // Funcionalidad de la función: Construye cada opción navegable del menú lateral con estado activo resaltado.
  Widget _construirOpcionMenu({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required String rutaDestino,
  }) {
    final bool estaActiva = rutaActual == rutaDestino;

    Color colorFondo = Colors.transparent;
    Color colorIcono = TemaConfig.colorTextoPrincipal;
    Color colorTexto = TemaConfig.colorTextoPrincipal;

    if (estaActiva) {
      colorFondo = const Color(0xFFFFEBEE);
      colorIcono = TemaConfig.colorPrimario;
      colorTexto = TemaConfig.colorPrimario;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Material(
        color: colorFondo,
        borderRadius: BorderRadius.circular(10),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: Icon(icono, color: colorIcono, size: 26),
          title: Text(
            titulo,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: colorTexto,
            ),
          ),
          subtitle: Text(
            subtitulo,
            style: const TextStyle(
              fontSize: 12,
              color: TemaConfig.colorTextoSecundario,
            ),
          ),
          onTap: () {
            _irASeccion(rutaDestino);
          },
        ),
      ),
    );
  }

  // Funcionalidad de la función: Construye el menú lateral completo de Paquetería Moreno.
  @override
  Widget build(BuildContext context) {
    final SesionControlador sesionControlador = Get.find<SesionControlador>();

    return Drawer(
      backgroundColor: TemaConfig.colorBlanco,
      child: SafeArea(
        child: Column(
          children: [
            Obx(() {
              final UsuarioModelo? usuario =
                  sesionControlador.usuarioActual.value;
              String nombre = 'Operador';
              String detalle = 'Piso de bodega';

              if (usuario != null) {
                nombre = usuario.nombre;
                detalle = '${usuario.nombreRol} · ${usuario.nombreSucursal}';
              }

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                color: TemaConfig.colorPrimario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: TemaConfig.colorBlanco,
                          child: Icon(
                            Icons.local_shipping,
                            color: TemaConfig.colorPrimario,
                            size: 26,
                          ),
                        ),
                        if (AmbienteConfig.esDesarrollo())
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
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
                    const SizedBox(height: 14),
                    const Text(
                      'Paquetería Moreno',
                      style: TextStyle(
                        color: TemaConfig.colorBlanco,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nombre,
                      style: const TextStyle(
                        color: TemaConfig.colorBlanco,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      detalle,
                      style: const TextStyle(
                        color: Color(0xFFFFCDD2),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _construirOpcionMenu(
                    icono: Icons.inventory_2_outlined,
                    titulo: 'Kardex',
                    subtitulo: 'Consultar y filtrar movimientos',
                    rutaDestino: RutasConfig.menu,
                  ),
                  _construirOpcionMenu(
                    icono: Icons.qr_code_scanner,
                    titulo: 'Capturar mercancías',
                    subtitulo: 'Escanear y dar de alta cajas o tarimas',
                    rutaDestino: RutasConfig.capturarMercancia,
                  ),
                  _construirOpcionMenu(
                    icono: Icons.warning_amber_rounded,
                    titulo: 'Ver incidencias',
                    subtitulo: 'Últimas incidencias registradas',
                    rutaDestino: RutasConfig.incidencias,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: TemaConfig.colorBorde),
            ListTile(
              leading: const Icon(
                Icons.notifications_active_outlined,
                color: TemaConfig.colorTextoPrincipal,
              ),
              title: const Text(
                'Notificaciones Push (FCM)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: TemaConfig.colorTextoPrincipal,
                ),
              ),
              subtitle: const Text(
                'Ver token FCM y probar alerta',
                style: TextStyle(
                  fontSize: 12,
                  color: TemaConfig.colorTextoSecundario,
                ),
              ),
              onTap: _mostrarDialogoPush,
            ),
            const Divider(height: 1, color: TemaConfig.colorBorde),
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: TemaConfig.colorPrimario,
              ),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: TemaConfig.colorPrimario,
                ),
              ),
              onTap: () {
                _confirmarCerrarSesion(sesionControlador);
              },
            ),
          ],
        ),
      ),
    );
  }
}
