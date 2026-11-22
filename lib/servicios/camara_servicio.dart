import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class CamaraServicio extends GetxService {
  final ImagePicker _selectorImagen = ImagePicker();

  // Funcionalidad de la función: Abre los ajustes del teléfono para habilitar el permiso de cámara si fue bloqueado.
  Future<void> abrirAjustesPermisos() async {
    await openAppSettings();
  }

  // Funcionalidad de la función: Solicita permiso de cámara, captura una foto comprimida y devuelve su ruta local.
  Future<String?> tomarFotoEvidencia() async {
    try {
      PermissionStatus estadoPermiso = await Permission.camera.status;

      if (estadoPermiso.isDenied) {
        estadoPermiso = await Permission.camera.request();
      }

      if (estadoPermiso.isPermanentlyDenied) {
        throw Exception(
          'El permiso de cámara está bloqueado. Habilítalo en los ajustes de la app.',
        );
      }

      if (!estadoPermiso.isGranted) {
        throw Exception(
          'Se necesita permiso de cámara para tomar la foto de evidencia.',
        );
      }

      final XFile? archivoFoto = await _selectorImagen.pickImage(
        source: ImageSource.camera,
        imageQuality: 75,
        maxWidth: 1280,
      );

      if (archivoFoto == null) {
        return null;
      }

      return archivoFoto.path;
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('No se pudo abrir la cámara para capturar la evidencia.');
    }
  }

  // Funcionalidad de la función: Permite elegir una imagen existente de la galería como respaldo de evidencia.
  Future<String?> seleccionarFotoGaleria() async {
    try {
      final XFile? archivoFoto = await _selectorImagen.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1280,
      );

      if (archivoFoto == null) {
        return null;
      }

      return archivoFoto.path;
    } catch (error) {
      throw Exception('No se pudo seleccionar la imagen de la galería.');
    }
  }
}
