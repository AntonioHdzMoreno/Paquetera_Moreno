import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/servicios/notificacion_servicio.dart';

// Funcionalidad de la función: Punto de entrada principal que inicializa Firebase y arranca Paquetería Moreno.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(manejarMensajeEnSegundoPlano);
    } catch (error) {
      debugPrint('No se pudo inicializar Firebase al arrancar: $error');
    }
  }

  runApp(const AplicacionPaqueteriaMoreno());
}

class AplicacionPaqueteriaMoreno extends StatelessWidget {
  const AplicacionPaqueteriaMoreno({super.key});

  // Funcionalidad de la función: Construye la raíz de la aplicación con GetMaterialApp, tema, rutas y bindings iniciales.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AmbienteConfig.nombreApp,
      debugShowCheckedModeBanner: false,
      theme: TemaConfig.obtenerTemaClaro(),
      initialBinding: InicialBinding(),
      initialRoute: RutasConfig.splash,
      getPages: RutasConfig.obtenerPaginas(),
    );
  }
}
