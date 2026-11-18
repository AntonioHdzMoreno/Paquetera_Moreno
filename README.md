# Paquetería Moreno

App en Flutter para control de bodega y paquetería (kardex de entradas/salidas, captura de cajas y tarimas, evidencia con cámara/GPS, incidencias y notificaciones push).

## Demo y descarga
- Web: https://antoniohdzmoreno.com/paqueteria_moreno/
- APK Android: https://antoniohdzmoreno.com/paqueteria_moreno/paqueteria_moreno.apk
- Acceso de prueba: `userpruebas` / `123456`

## Qué incluye
- Login con JWT guardado de forma cifrada (`flutter_secure_storage`).
- Listado de kardex con filtros por estatus y pull-to-refresh.
- Captura de mercancías con escáner de códigos de barras/QR (`mobile_scanner`).
- Detalle de folio con ubicación GPS (`geolocator`), foto (`image_picker`) y registro de incidencias.
- Historial de incidencias y notificaciones push con Firebase (`firebase_messaging` + `flutter_local_notifications`).

## Stack y librerías
- Flutter / Dart (MVC + `get` para estado, rutas y `GetConnect`)
- Backend en PHP 8 + PDO (`backend_php/`) conectado a MySQL (`backend_nodejs/base_datos.sql`)
- `flutter_secure_storage`, `geolocator`, `permission_handler`, `image_picker`, `mobile_scanner`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `url_launcher`

## Cómo correrlo en local
```bash
# Backend PHP (con MySQL local en Laragon)
php -S 0.0.0.0:3000 -t backend_php backend_php/index.php

# App Flutter
flutter run --dart-define-from-file=env/dev.json
```
