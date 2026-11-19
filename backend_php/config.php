<?php
// Configuración general de MySQL y JWT para la API de Paquetería Moreno.
// En desarrollo (Laragon) usa los valores por defecto de aquí abajo.
// En producción (Hostinger) crea un archivo config_local.php a partir de config_local.ejemplo.php.

$configuracionLocal = [];
$rutaConfigLocal = __DIR__ . '/config_local.php';
if (file_exists($rutaConfigLocal)) {
    $datosLocales = require $rutaConfigLocal;
    if (is_array($datosLocales)) {
        $configuracionLocal = $datosLocales;
    }
}

// Funcionalidad de la función: Obtiene un valor de configuración priorizando config_local.php, luego variables de entorno y finalmente un valor por defecto.
function obtenerConfiguracion(string $clave, string $valorPorDefecto): string
{
    global $configuracionLocal;

    if (array_key_exists($clave, $configuracionLocal)) {
        return (string) $configuracionLocal[$clave];
    }

    $valorEntorno = getenv($clave);
    if ($valorEntorno !== false) {
        return (string) $valorEntorno;
    }

    return $valorPorDefecto;
}

define('DB_HOST', obtenerConfiguracion('DB_HOST', '127.0.0.1'));
define('DB_PORT', obtenerConfiguracion('DB_PORT', '3306'));
define('DB_USER', obtenerConfiguracion('DB_USER', 'root'));
define('DB_PASSWORD', obtenerConfiguracion('DB_PASSWORD', ''));
define('DB_NAME', obtenerConfiguracion('DB_NAME', 'paqueteria_moreno'));
define('CLAVE_JWT', obtenerConfiguracion('CLAVE_JWT', 'paqueteria_moreno_clave_dev_2026'));
define('DURACION_TOKEN_SEGUNDOS', 8 * 60 * 60); // 8 horas
