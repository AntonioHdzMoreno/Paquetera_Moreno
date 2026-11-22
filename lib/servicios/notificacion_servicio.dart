import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';

// Funcionalidad de la función: Atiende mensajes push recibidos cuando la app está en segundo plano o cerrada.
@pragma('vm:entry-point')
Future<void> manejarMensajeEnSegundoPlano(RemoteMessage mensaje) async {
  await Firebase.initializeApp();
  debugPrint('FCM (background/terminated) recibido: ${mensaje.messageId}');
}

class NotificacionServicio extends GetxService {
  static const String idCanalAndroid = 'canal_paqueteria_moreno';
  static const String nombreCanalAndroid = 'Alertas de Paquetería Moreno';
  static const String descripcionCanalAndroid =
      'Avisos de nuevas recepciones e incidencias en bodega';

  final FlutterLocalNotificationsPlugin _notificacionesLocales =
      FlutterLocalNotificationsPlugin();

  final RxString tokenFcm = ''.obs;
  final RxString estadoPermiso = 'Pendiente'.obs;
  bool _inicializado = false;

  // Funcionalidad de la función: Inicia la configuración de notificaciones al registrarse el servicio en GetX.
  @override
  void onInit() {
    super.onInit();
    inicializarNotificaciones();
  }

  // Funcionalidad de la función: Configura permisos, canal Android, token FCM y listeners para los 3 estados de la app.
  Future<void> inicializarNotificaciones() async {
    if (_inicializado || kIsWeb) {
      return;
    }

    try {
      await _configurarNotificacionesLocales();
      await _solicitarPermisos();
      await _obtenerYEscucharToken();

      // Estado 1 (Foreground): La app está abierta en pantalla; mostramos alerta local visible.
      FirebaseMessaging.onMessage.listen(_alRecibirMensajeEnPrimerPlano);

      // Estado 2 (Background): La app estaba minimizada y el usuario tocó la notificación.
      FirebaseMessaging.onMessageOpenedApp
          .listen(_alAbrirNotificacionDesdeSegundoPlano);

      // Estado 3 (Terminated): La app estaba cerrada y se abrió tocando una notificación.
      final RemoteMessage? mensajeInicial =
          await FirebaseMessaging.instance.getInitialMessage();
      if (mensajeInicial != null) {
        _alAbrirNotificacionDesdeSegundoPlano(mensajeInicial);
      }

      _inicializado = true;
    } catch (error) {
      debugPrint('Error al inicializar notificaciones FCM: $error');
    }
  }

  // Funcionalidad de la función: Inicializa flutter_local_notifications y crea el canal de alta prioridad en Android.
  Future<void> _configurarNotificacionesLocales() async {
    const AndroidInitializationSettings configuracionAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings configuracionIos =
        DarwinInitializationSettings();

    const InitializationSettings configuracionGeneral = InitializationSettings(
      android: configuracionAndroid,
      iOS: configuracionIos,
    );

    await _notificacionesLocales.initialize(
      settings: configuracionGeneral,
      onDidReceiveNotificationResponse: _alTocarNotificacionLocal,
    );

    const AndroidNotificationChannel canalAndroid = AndroidNotificationChannel(
      idCanalAndroid,
      nombreCanalAndroid,
      description: descripcionCanalAndroid,
      importance: Importance.high,
    );

    final AndroidFlutterLocalNotificationsPlugin? pluginAndroid =
        _notificacionesLocales.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (pluginAndroid != null) {
      await pluginAndroid.createNotificationChannel(canalAndroid);
      await pluginAndroid.requestNotificationsPermission();
    }
  }

  // Funcionalidad de la función: Solicita permiso de notificaciones push al sistema operativo.
  Future<void> _solicitarPermisos() async {
    final NotificationSettings ajustes =
        await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (ajustes.authorizationStatus == AuthorizationStatus.authorized) {
      estadoPermiso.value = 'Autorizado';
    } else if (ajustes.authorizationStatus == AuthorizationStatus.provisional) {
      estadoPermiso.value = 'Provisional';
    } else {
      estadoPermiso.value = 'Denegado';
    }
  }

  // Funcionalidad de la función: Obtiene el token FCM único del dispositivo y escucha renovaciones automáticas.
  Future<void> _obtenerYEscucharToken() async {
    // Mantenemos getToken/onTokenRefresh para pruebas directas desde Firebase Console Messaging.
    // ignore: deprecated_member_use
    final String? token = await FirebaseMessaging.instance.getToken();
    if (token != null && token.isNotEmpty) {
      tokenFcm.value = token;
      debugPrint('================ TOKEN FCM ================');
      debugPrint(token);
      debugPrint('===========================================');
    }

    // ignore: deprecated_member_use
    FirebaseMessaging.instance.onTokenRefresh.listen((String nuevoToken) {
      tokenFcm.value = nuevoToken;
      debugPrint('Token FCM renovado: $nuevoToken');
    });

    await FirebaseMessaging.instance.subscribeToTopic('bodega_general');
  }

  // Funcionalidad de la función: Muestra una notificación local cuando llega un push con la app en primer plano.
  Future<void> _alRecibirMensajeEnPrimerPlano(RemoteMessage mensaje) async {
    final RemoteNotification? notificacion = mensaje.notification;

    String titulo = 'Paquetería Moreno';
    String cuerpo = 'Tienes una nueva alerta de bodega.';

    if (notificacion != null) {
      if (notificacion.title != null && notificacion.title!.isNotEmpty) {
        titulo = notificacion.title!;
      }
      if (notificacion.body != null && notificacion.body!.isNotEmpty) {
        cuerpo = notificacion.body!;
      }
    }

    await mostrarNotificacionLocal(
      titulo: titulo,
      cuerpo: cuerpo,
      payload: mensaje.data['ruta']?.toString(),
    );
  }

  // Funcionalidad de la función: Maneja la acción cuando el operador toca una notificación recibida en background o terminated.
  void _alAbrirNotificacionDesdeSegundoPlano(RemoteMessage mensaje) {
    final String titulo = mensaje.notification?.title ?? 'Alerta de bodega';
    final String cuerpo =
        mensaje.notification?.body ?? 'Revisa las actualizaciones del kardex.';
    final String? rutaDestino = mensaje.data['ruta']?.toString();

    _navegarSegunPayload(rutaDestino);

    Get.snackbar(
      titulo,
      cuerpo,
      snackPosition: SnackPosition.TOP,
      backgroundColor: TemaConfig.colorTextoPrincipal,
      colorText: TemaConfig.colorBlanco,
      margin: const EdgeInsets.all(16),
    );
  }

  // Funcionalidad de la función: Maneja el toque del operador sobre una notificación local en primer plano.
  void _alTocarNotificacionLocal(NotificationResponse respuesta) {
    _navegarSegunPayload(respuesta.payload);
  }

  // Funcionalidad de la función: Redirige a la pantalla indicada por el payload si corresponde a una ruta válida.
  void _navegarSegunPayload(String? rutaDestino) {
    if (rutaDestino == null || rutaDestino.trim().isEmpty) {
      return;
    }

    if (rutaDestino == RutasConfig.incidencias) {
      Get.offAllNamed(RutasConfig.incidencias);
      return;
    }

    if (rutaDestino == RutasConfig.menu) {
      Get.offAllNamed(RutasConfig.menu);
    }
  }

  // Funcionalidad de la función: Dibuja una notificación local en la barra del sistema usando el canal de alta prioridad.
  Future<void> mostrarNotificacionLocal({
    required String titulo,
    required String cuerpo,
    String? payload,
  }) async {
    if (kIsWeb) {
      return;
    }

    const AndroidNotificationDetails detallesAndroid =
        AndroidNotificationDetails(
      idCanalAndroid,
      nombreCanalAndroid,
      channelDescription: descripcionCanalAndroid,
      importance: Importance.high,
      priority: Priority.high,
      color: TemaConfig.colorPrimario,
    );

    const DarwinNotificationDetails detallesIos = DarwinNotificationDetails();

    const NotificationDetails detalles = NotificationDetails(
      android: detallesAndroid,
      iOS: detallesIos,
    );

    final int idUnico = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _notificacionesLocales.show(
      id: idUnico,
      title: titulo,
      body: cuerpo,
      notificationDetails: detalles,
      payload: payload,
    );
  }
}
