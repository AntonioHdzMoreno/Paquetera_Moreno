class AmbienteConfig {
  static const String ambiente = String.fromEnvironment(
    'AMBIENTE',
    defaultValue: 'DEV',
  );

  static const String urlBaseApi = String.fromEnvironment(
    'URL_BASE_API',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  static const String nombreApp = String.fromEnvironment(
    'NOMBRE_APP',
    defaultValue: 'Paquetería Moreno',
  );

  // Funcionalidad de la función: Indica si la aplicación corre en ambiente de desarrollo.
  static bool esDesarrollo() {
    return ambiente.toUpperCase() == 'DEV';
  }
}
