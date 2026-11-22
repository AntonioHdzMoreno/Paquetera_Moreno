import 'package:url_launcher/url_launcher.dart';

// Funcionalidad de la función: Abre el enlace del APK en el navegador externo desde plataformas móviles o de escritorio.
Future<bool> ejecutarDescargaApk({
  required String url,
  required String nombreArchivo,
}) async {
  final Uri uri = Uri.parse(url);
  return launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  );
}
