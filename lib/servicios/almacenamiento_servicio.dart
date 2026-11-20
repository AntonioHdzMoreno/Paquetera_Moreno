import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class AlmacenamientoServicio extends GetxService {
  static const String _claveTokenSesion = 'token_sesion_paqueteria_moreno';

  final FlutterSecureStorage _almacenamiento = const FlutterSecureStorage();

  // Funcionalidad de la función: Guarda el token JWT de sesión de forma cifrada en el dispositivo.
  Future<void> guardarToken(String token) async {
    try {
      await _almacenamiento.write(key: _claveTokenSesion, value: token);
    } catch (error) {
      throw Exception('No se pudo guardar la sesión de forma segura.');
    }
  }

  // Funcionalidad de la función: Lee y devuelve el token JWT guardado, o null si no existe.
  Future<String?> obtenerToken() async {
    try {
      final String? tokenGuardado = await _almacenamiento.read(
        key: _claveTokenSesion,
      );
      return tokenGuardado;
    } catch (error) {
      return null;
    }
  }

  // Funcionalidad de la función: Elimina el token JWT guardado al cerrar sesión o expirar.
  Future<void> eliminarToken() async {
    try {
      await _almacenamiento.delete(key: _claveTokenSesion);
    } catch (error) {
      throw Exception('No se pudo limpiar la sesión guardada.');
    }
  }

  // Funcionalidad de la función: Verifica si existe un token válido almacenado en el dispositivo.
  Future<bool> tieneSesionGuardada() async {
    final String? token = await obtenerToken();
    if (token == null || token.trim().isEmpty) {
      return false;
    }
    return true;
  }
}
