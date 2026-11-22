import 'package:paqueteria_moreno/servicios/descarga_apk_movil.dart'
    if (dart.library.js_interop) 'package:paqueteria_moreno/servicios/descarga_apk_web.dart'
    as plataforma_descarga;

class DescargaApkServicio {
  static const String urlApkProduccion =
      'https://antoniohdzmoreno.com/paqueteria_moreno/paqueteria_moreno.apk';
  static const String nombreArchivoApk = 'paqueteria_moreno.apk';

  // Funcionalidad de la función: Dispara la descarga directa del APK en Web o abre el enlace en dispositivos móviles.
  static Future<bool> descargarApk() async {
    return plataforma_descarga.ejecutarDescargaApk(
      url: urlApkProduccion,
      nombreArchivo: nombreArchivoApk,
    );
  }
}
