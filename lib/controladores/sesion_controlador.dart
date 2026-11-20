import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/rutas_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/modelos/usuario_modelo.dart';
import 'package:paqueteria_moreno/servicios/almacenamiento_servicio.dart';
import 'package:paqueteria_moreno/servicios/api_servicio.dart';

class SesionControlador extends GetxController {
  final AlmacenamientoServicio _almacenamientoServicio =
      Get.find<AlmacenamientoServicio>();
  final ApiServicio _apiServicio = Get.find<ApiServicio>();

  final RxBool cargando = false.obs;
  final RxString mensajeError = ''.obs;
  final Rxn<UsuarioModelo> usuarioActual = Rxn<UsuarioModelo>();

  // Funcionalidad de la función: Quita el prefijo técnico de una excepción para mostrar un mensaje limpio al usuario.
  String _limpiarMensajeError(Object error) {
    final String texto = error.toString();
    if (texto.startsWith('Exception: ')) {
      return texto.substring(11);
    }
    return texto;
  }

  // Funcionalidad de la función: Muestra un aviso visual uniforme en pantalla cuando ocurre un error o confirmación.
  void _mostrarAviso({
    required String titulo,
    required String mensaje,
    required bool esError,
  }) {
    Color colorFondo = TemaConfig.colorTextoPrincipal;
    if (esError) {
      colorFondo = TemaConfig.colorPrimario;
    }

    Get.snackbar(
      titulo,
      mensaje,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: colorFondo,
      colorText: TemaConfig.colorBlanco,
      margin: const EdgeInsets.all(16),
    );
  }

  // Funcionalidad de la función: Revisa al abrir la app si existe un token válido y redirige al Menú o al Login.
  Future<void> verificarSesion() async {
    final bool tieneToken = await _almacenamientoServicio.tieneSesionGuardada();

    if (!tieneToken) {
      Get.offAllNamed(RutasConfig.login);
      return;
    }

    try {
      final Map<String, dynamic> respuesta = await _apiServicio.obtenerPerfil();
      if (respuesta['usuario'] is Map<String, dynamic>) {
        final Map<String, dynamic> datosUsuario =
            respuesta['usuario'] as Map<String, dynamic>;
        usuarioActual.value = UsuarioModelo.fromJson(datosUsuario);
        Get.offAllNamed(RutasConfig.menu);
        return;
      }

      await _almacenamientoServicio.eliminarToken();
      Get.offAllNamed(RutasConfig.login);
    } catch (error) {
      await _almacenamientoServicio.eliminarToken();
      usuarioActual.value = null;
      Get.offAllNamed(RutasConfig.login);
    }
  }

  // Funcionalidad de la función: Valida credenciales, guarda el token seguro, carga el usuario y navega al Menú.
  Future<void> iniciarSesion({
    required String usuario,
    required String contrasena,
  }) async {
    mensajeError.value = '';

    if (usuario.trim().isEmpty || contrasena.trim().isEmpty) {
      mensajeError.value = 'Ingresa tu usuario y contraseña para continuar.';
      _mostrarAviso(
        titulo: 'Datos incompletos',
        mensaje: mensajeError.value,
        esError: true,
      );
      return;
    }

    cargando.value = true;

    try {
      final Map<String, dynamic> respuesta = await _apiServicio.iniciarSesion(
        usuario: usuario,
        contrasena: contrasena,
      );

      final String token = (respuesta['token'] ?? '').toString();
      if (token.isEmpty) {
        throw Exception('El servidor no devolvió un token de sesión válido.');
      }

      await _almacenamientoServicio.guardarToken(token);

      if (respuesta['usuario'] is Map<String, dynamic>) {
        final Map<String, dynamic> datosUsuario =
            respuesta['usuario'] as Map<String, dynamic>;
        usuarioActual.value = UsuarioModelo.fromJson(datosUsuario);
      }

      Get.offAllNamed(RutasConfig.menu);
    } catch (error) {
      mensajeError.value = _limpiarMensajeError(error);
      _mostrarAviso(
        titulo: 'No se pudo iniciar sesión',
        mensaje: mensajeError.value,
        esError: true,
      );
    } finally {
      cargando.value = false;
    }
  }

  // Funcionalidad de la función: Borra el token seguro, limpia el usuario en memoria y regresa a la pantalla de Login.
  Future<void> cerrarSesion() async {
    try {
      await _almacenamientoServicio.eliminarToken();
    } catch (error) {
      _mostrarAviso(
        titulo: 'Aviso',
        mensaje: _limpiarMensajeError(error),
        esError: true,
      );
    }

    usuarioActual.value = null;
    mensajeError.value = '';
    Get.offAllNamed(RutasConfig.login);
  }
}
