import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class CoordenadasUbicacion {
  final double latitud;
  final double longitud;

  const CoordenadasUbicacion({
    required this.latitud,
    required this.longitud,
  });
}

class UbicacionServicio extends GetxService {
  // Funcionalidad de la función: Abre los ajustes del teléfono para que el usuario habilite permisos bloqueados.
  Future<void> abrirAjustesPermisos() async {
    await openAppSettings();
  }

  // Funcionalidad de la función: Valida el GPS activo, pide permiso de ubicación y devuelve latitud y longitud actuales.
  Future<CoordenadasUbicacion> obtenerUbicacionActual() async {
    try {
      final bool servicioActivo = await Geolocator.isLocationServiceEnabled();
      if (!servicioActivo) {
        throw Exception(
          'El GPS del dispositivo está apagado. Enciéndelo e intenta de nuevo.',
        );
      }

      PermissionStatus estadoPermiso = await Permission.locationWhenInUse.status;

      if (estadoPermiso.isDenied) {
        estadoPermiso = await Permission.locationWhenInUse.request();
      }

      if (estadoPermiso.isPermanentlyDenied) {
        throw Exception(
          'El permiso de ubicación está bloqueado. Habilítalo en los ajustes de la app.',
        );
      }

      if (!estadoPermiso.isGranted) {
        throw Exception(
          'Se necesita permiso de ubicación para registrar el andén o patio.',
        );
      }

      final Position posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      return CoordenadasUbicacion(
        latitud: posicion.latitude,
        longitud: posicion.longitude,
      );
    } catch (error) {
      if (error is Exception) {
        rethrow;
      }
      throw Exception('No se pudo obtener la ubicación GPS actual.');
    }
  }
}
