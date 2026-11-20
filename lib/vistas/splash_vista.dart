import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/sesion_controlador.dart';

class SplashVista extends StatefulWidget {
  const SplashVista({super.key});

  // Funcionalidad de la función: Crea el estado mutable de la pantalla de arranque (Splash).
  @override
  State<SplashVista> createState() => _SplashVistaState();
}

class _SplashVistaState extends State<SplashVista> {
  // Funcionalidad de la función: Programa la verificación de sesión justo después de dibujar el primer frame.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(_ejecutarVerificacion);
  }

  // Funcionalidad de la función: Solicita al SesionControlador verificar si ya existe una sesión válida.
  void _ejecutarVerificacion(Duration tiempoFrame) {
    final SesionControlador sesionControlador = Get.find<SesionControlador>();
    sesionControlador.verificarSesion();
  }

  // Funcionalidad de la función: Construye la interfaz visual de carga inicial de Paquetería Moreno.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TemaConfig.colorPrimario,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_shipping_rounded,
                  size: 84,
                  color: TemaConfig.colorBlanco,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Paquetería Moreno',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: TemaConfig.colorBlanco,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bodega, Kardex e Incidencias',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: TemaConfig.colorBlanco,
                    fontSize: 15,
                  ),
                ),
                if (AmbienteConfig.esDesarrollo()) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: TemaConfig.colorTextoPrincipal,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'AMBIENTE DEV',
                      style: TextStyle(
                        color: TemaConfig.colorBlanco,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 36),
                const CircularProgressIndicator(
                  color: TemaConfig.colorBlanco,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Verificando sesión...',
                  style: TextStyle(
                    color: TemaConfig.colorBlanco,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
