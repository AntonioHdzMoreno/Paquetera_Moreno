import 'package:get/get.dart';
import 'package:paqueteria_moreno/controladores/capturar_mercancia_controlador.dart';
import 'package:paqueteria_moreno/controladores/detalle_kardex_controlador.dart';
import 'package:paqueteria_moreno/controladores/incidencias_controlador.dart';
import 'package:paqueteria_moreno/controladores/kardex_controlador.dart';
import 'package:paqueteria_moreno/controladores/sesion_controlador.dart';
import 'package:paqueteria_moreno/servicios/almacenamiento_servicio.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';
import 'package:paqueteria_moreno/servicios/camara_servicio.dart';
import 'package:paqueteria_moreno/servicios/notificacion_servicio.dart';
import 'package:paqueteria_moreno/servicios/ubicacion_servicio.dart';
import 'package:paqueteria_moreno/vistas/capturar_mercancia_vista.dart';
import 'package:paqueteria_moreno/vistas/detalle_kardex_vista.dart';
import 'package:paqueteria_moreno/vistas/incidencias_vista.dart';
import 'package:paqueteria_moreno/vistas/login_vista.dart';
import 'package:paqueteria_moreno/vistas/menu_vista.dart';
import 'package:paqueteria_moreno/vistas/splash_vista.dart';

class InicialBinding extends Bindings {
  // Funcionalidad de la función: Registra las dependencias globales necesarias al arrancar la aplicación.
  @override
  void dependencies() {
    final AlmacenamientoServicio almacenamientoServicio = Get.put(
      AlmacenamientoServicio(),
      permanent: true,
    );

    Get.put(
      ApiServicio(almacenamientoServicio),
      permanent: true,
    );

    Get.put(
      SesionControlador(),
      permanent: true,
    );

    Get.put(
      NotificacionServicio(),
      permanent: true,
    );
  }
}

class MenuBinding extends Bindings {
  // Funcionalidad de la función: Inyecta KardexControlador de forma diferida al entrar a la pantalla de Menú.
  @override
  void dependencies() {
    Get.lazyPut<KardexControlador>(() {
      return KardexControlador();
    });
  }
}

class DetalleKardexBinding extends Bindings {
  // Funcionalidad de la función: Inyecta servicios de GPS, cámara y DetalleKardexControlador al abrir un movimiento.
  @override
  void dependencies() {
    Get.lazyPut<UbicacionServicio>(() {
      return UbicacionServicio();
    });
    Get.lazyPut<CamaraServicio>(() {
      return CamaraServicio();
    });
    Get.lazyPut<DetalleKardexControlador>(() {
      return DetalleKardexControlador();
    });
  }
}

class CapturarMercanciaBinding extends Bindings {
  // Funcionalidad de la función: Inyecta CapturarMercanciaControlador al abrir la pantalla de captura.
  @override
  void dependencies() {
    Get.lazyPut<CapturarMercanciaControlador>(() {
      return CapturarMercanciaControlador();
    });
  }
}

class IncidenciasBinding extends Bindings {
  // Funcionalidad de la función: Inyecta IncidenciasControlador al abrir el historial de incidencias.
  @override
  void dependencies() {
    Get.lazyPut<IncidenciasControlador>(() {
      return IncidenciasControlador();
    });
  }
}

class RutasConfig {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String menu = '/menu';
  static const String detalleKardex = '/detalle-kardex';
  static const String capturarMercancia = '/capturar-mercancia';
  static const String incidencias = '/incidencias';

  // Funcionalidad de la función: Devuelve la lista centralizada de páginas y rutas con GetPage.
  static List<GetPage<dynamic>> obtenerPaginas() {
    return [
      GetPage(
        name: splash,
        page: () {
          return const SplashVista();
        },
      ),
      GetPage(
        name: login,
        page: () {
          return const LoginVista();
        },
      ),
      GetPage(
        name: menu,
        page: () {
          return const MenuVista();
        },
        binding: MenuBinding(),
      ),
      GetPage(
        name: detalleKardex,
        page: () {
          return const DetalleKardexVista();
        },
        binding: DetalleKardexBinding(),
      ),
      GetPage(
        name: capturarMercancia,
        page: () {
          return const CapturarMercanciaVista();
        },
        binding: CapturarMercanciaBinding(),
      ),
      GetPage(
        name: incidencias,
        page: () {
          return const IncidenciasVista();
        },
        binding: IncidenciasBinding(),
      ),
    ];
  }
}
