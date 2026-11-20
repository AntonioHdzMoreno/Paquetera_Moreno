import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:paqueteria_moreno/config/ambiente_config.dart';
import 'package:paqueteria_moreno/config/tema_config.dart';
import 'package:paqueteria_moreno/controladores/sesion_controlador.dart';
import 'package:paqueteria_moreno/servicios/descarga_apk_servicio.dart';

class LoginVista extends StatefulWidget {
  const LoginVista({super.key});

  // Funcionalidad de la función: Crea el estado del formulario de inicio de sesión.
  @override
  State<LoginVista> createState() => _LoginVistaState();
}

class _LoginVistaState extends State<LoginVista> {
  final SesionControlador _sesionControlador = Get.find<SesionControlador>();
  final GlobalKey<FormState> _claveFormulario = GlobalKey<FormState>();
  final TextEditingController _usuarioControlador =
      TextEditingController(text: 'userpruebas');
  final TextEditingController _contrasenaControlador =
      TextEditingController(text: '123456');

  bool _ocultarContrasena = true;

  // Funcionalidad de la función: Libera los controladores de texto cuando se cierra la pantalla de Login.
  @override
  void dispose() {
    _usuarioControlador.dispose();
    _contrasenaControlador.dispose();
    super.dispose();
  }

  // Funcionalidad de la función: Alterna entre mostrar y ocultar los caracteres de la contraseña.
  void _cambiarVisibilidadContrasena() {
    setState(() {
      _ocultarContrasena = !_ocultarContrasena;
    });
  }

  // Funcionalidad de la función: Valida que el campo de usuario no esté vacío.
  String? _validarUsuario(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingresa tu usuario (ejemplo: userpruebas).';
    }
    return null;
  }

  // Funcionalidad de la función: Valida que la contraseña no esté vacía y tenga longitud mínima.
  String? _validarContrasena(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Ingresa tu contraseña.';
    }
    if (valor.trim().length < 4) {
      return 'La contraseña debe tener al menos 4 caracteres.';
    }
    return null;
  }

  // Funcionalidad de la función: Dispara la descarga directa de la versión Android (APK) desde Hostinger.
  Future<void> _descargarVersionAndroid() async {
    final bool descargado = await DescargaApkServicio.descargarApk();

    if (!descargado) {
      Get.snackbar(
        'Enlace de descarga',
        DescargaApkServicio.urlApkProduccion,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: TemaConfig.colorPrimario,
        colorText: TemaConfig.colorBlanco,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  // Funcionalidad de la función: Construye la nota visible solo en Web indicando que la app es móvil y ofreciendo el APK.
  Widget _construirAvisoVersionWeb() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TemaConfig.colorPrimario, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(
                Icons.smartphone_rounded,
                color: TemaConfig.colorPrimario,
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Versión de vista previa Web',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: TemaConfig.colorTextoPrincipal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Esta aplicación está pensada para usarse en móviles; algunos detalles como los tamaños o funciones podrían no funcionar adecuadamente. Para descargar la versión de Android:',
            style: TextStyle(
              fontSize: 13,
              color: TemaConfig.colorTextoPrincipal,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: TemaConfig.colorPrimario,
              side: const BorderSide(
                color: TemaConfig.colorPrimario,
                width: 1.5,
              ),
              minimumSize: const Size(double.infinity, 44),
            ),
            onPressed: _descargarVersionAndroid,
            icon: const Icon(Icons.android),
            label: const Text('DESCARGAR VERSIÓN ANDROID (APK)'),
          ),
        ],
      ),
    );
  }

  // Funcionalidad de la función: Rellena las credenciales de prueba para ingresar en un solo paso.
  void _llenarCredencialesDemo() {
    _usuarioControlador.text = 'userpruebas';
    _contrasenaControlador.text = '123456';
  }

  // Funcionalidad de la función: Valida el formulario y solicita al SesionControlador iniciar sesión.
  Future<void> _enviarFormulario() async {
    final bool esValido = _claveFormulario.currentState?.validate() ?? false;
    if (!esValido) {
      return;
    }

    FocusScope.of(context).unfocus();

    await _sesionControlador.iniciarSesion(
      usuario: _usuarioControlador.text,
      contrasena: _contrasenaControlador.text,
    );
  }

  // Funcionalidad de la función: Construye el botón principal de acceso reaccionando al estado de carga.
  Widget _construirBotonIngresar() {
    final bool estaCargando = _sesionControlador.cargando.value;

    if (estaCargando) {
      return const SizedBox(
        height: 52,
        child: ElevatedButton(
          onPressed: null,
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: TemaConfig.colorBlanco,
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: 'Botón iniciar sesión en Paquetería Moreno',
      child: ElevatedButton(
        onPressed: _enviarFormulario,
        child: const Text('INICIAR SESIÓN'),
      ),
    );
  }

  // Funcionalidad de la función: Construye la interfaz visual completa de la pantalla de Login.
  @override
  Widget build(BuildContext context) {
    IconData iconoContrasena = Icons.visibility_outlined;
    if (_ocultarContrasena) {
      iconoContrasena = Icons.visibility_off_outlined;
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _claveFormulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (kIsWeb) _construirAvisoVersionWeb(),
                    if (AmbienteConfig.esDesarrollo()) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: TemaConfig.colorTextoPrincipal,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          'DEV',
                          style: TextStyle(
                            color: TemaConfig.colorBlanco,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Icon(
                    Icons.local_shipping_rounded,
                    size: 72,
                    color: TemaConfig.colorPrimario,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Paquetería Moreno',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: TemaConfig.colorTextoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Acceso para personal de bodega',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: TemaConfig.colorTextoSecundario,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _usuarioControlador,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    validator: _validarUsuario,
                    decoration: const InputDecoration(
                      labelText: 'Usuario',
                      hintText: 'Ej. userpruebas',
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: TemaConfig.colorTextoPrincipal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _contrasenaControlador,
                    obscureText: _ocultarContrasena,
                    textInputAction: TextInputAction.done,
                    validator: _validarContrasena,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      hintText: 'Ingresa tu contraseña',
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: TemaConfig.colorTextoPrincipal,
                      ),
                      suffixIcon: IconButton(
                        onPressed: _cambiarVisibilidadContrasena,
                        icon: Icon(
                          iconoContrasena,
                          color: TemaConfig.colorTextoPrincipal,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Obx(_construirBotonIngresar),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cuenta demo precargada (acceso rápido)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: TemaConfig.colorTextoPrincipal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Usuario: userpruebas  |  Contraseña: 123456',
                            style: TextStyle(
                              color: TemaConfig.colorTextoSecundario,
                            ),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: _llenarCredencialesDemo,
                            child: const Text('Restaurar datos demo'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}
