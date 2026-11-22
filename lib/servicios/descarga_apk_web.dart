import 'package:web/web.dart' as web;

// Funcionalidad de la función: Fuerza la descarga directa del APK en navegador Web usando una etiqueta <a> con atributo download.
Future<bool> ejecutarDescargaApk({
  required String url,
  required String nombreArchivo,
}) async {
  final web.HTMLAnchorElement enlace =
      web.document.createElement('a') as web.HTMLAnchorElement;
  enlace.href = url;
  enlace.download = nombreArchivo;
  enlace.style.display = 'none';
  web.document.body?.append(enlace);
  enlace.click();
  enlace.remove();
  return true;
}
