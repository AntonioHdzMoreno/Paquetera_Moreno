<?php
// Plantilla de configuración para producción en Hostinger.
// Instrucciones:
// 1. Copia este archivo como "config_local.php" dentro de la carpeta del API en Hostinger.
// 2. Reemplaza los valores con los datos reales de tu base de datos MySQL en hPanel.
// 3. Nunca subas "config_local.php" a GitHub (ya está ignorado en .gitignore).

return [
    'DB_HOST' => 'localhost',
    'DB_PORT' => '3306',
    'DB_USER' => 'u000000000_paqueteria',
    'DB_PASSWORD' => 'TU_CONTRASENA_MYSQL_HOSTINGER',
    'DB_NAME' => 'u000000000_paqueteria_moreno',
    'CLAVE_JWT' => 'cambia_esta_clave_por_una_cadena_larga_y_secreta',
];
