<?php
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/utilidades.php';

// Funcionalidad de la función: Codifica texto en formato Base64URL sin relleno, estándar para JWT.
function codificarBase64Url(string $texto): string
{
    $base64 = base64_encode($texto);
    $urlSeguro = strtr($base64, '+/', '-_');
    return rtrim($urlSeguro, '=');
}

// Funcionalidad de la función: Decodifica una cadena Base64URL a texto original.
function decodificarBase64Url(string $texto): string|false
{
    $estandar = strtr($texto, '-_', '+/');
    $residuo = strlen($estandar) % 4;
    if ($residuo > 0) {
        $estandar .= str_repeat('=', 4 - $residuo);
    }
    return base64_decode($estandar, true);
}

// Funcionalidad de la función: Genera un token JWT firmado con HMAC-SHA256 y fecha de expiración.
function generarTokenJwt(array $datosUsuario): string
{
    $ahora = time();

    $encabezado = [
        'alg' => 'HS256',
        'typ' => 'JWT',
    ];

    $carga = [
        'id' => (int) $datosUsuario['id'],
        'user' => (string) $datosUsuario['user'],
        'id_rol' => (int) $datosUsuario['id_rol'],
        'iat' => $ahora,
        'exp' => $ahora + DURACION_TOKEN_SEGUNDOS,
    ];

    $encabezadoCodificado = codificarBase64Url(json_encode($encabezado));
    $cargaCodificada = codificarBase64Url(json_encode($carga));
    $firmaCruda = hash_hmac('sha256', $encabezadoCodificado . '.' . $cargaCodificada, CLAVE_JWT, true);
    $firmaCodificada = codificarBase64Url($firmaCruda);

    return $encabezadoCodificado . '.' . $cargaCodificada . '.' . $firmaCodificada;
}

// Funcionalidad de la función: Valida la firma y vigencia de un token JWT y devuelve sus datos o null si falla.
function validarTokenJwt(string $token): ?array
{
    $partes = explode('.', $token);
    if (count($partes) !== 3) {
        return null;
    }

    $encabezadoCodificado = $partes[0];
    $cargaCodificada = $partes[1];
    $firmaRecibida = $partes[2];

    $firmaEsperadaCruda = hash_hmac('sha256', $encabezadoCodificado . '.' . $cargaCodificada, CLAVE_JWT, true);
    $firmaEsperada = codificarBase64Url($firmaEsperadaCruda);

    if (!hash_equals($firmaEsperada, $firmaRecibida)) {
        return null;
    }

    $cargaJson = decodificarBase64Url($cargaCodificada);
    if ($cargaJson === false) {
        return null;
    }

    $datos = json_decode($cargaJson, true);
    if (!is_array($datos)) {
        return null;
    }

    if (isset($datos['exp']) && time() >= (int) $datos['exp']) {
        return null;
    }

    return $datos;
}

// Funcionalidad de la función: Lee el encabezado Authorization desde las distintas fuentes que usa Apache, LiteSpeed o PHP CLI.
function obtenerEncabezadoAuthorization(): string
{
    if (!empty($_SERVER['HTTP_AUTHORIZATION'])) {
        return trim((string) $_SERVER['HTTP_AUTHORIZATION']);
    }

    if (!empty($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
        return trim((string) $_SERVER['REDIRECT_HTTP_AUTHORIZATION']);
    }

    if (function_exists('getallheaders')) {
        $encabezados = getallheaders();
        if (is_array($encabezados)) {
            foreach ($encabezados as $clave => $valor) {
                if (strtolower((string) $clave) === 'authorization') {
                    return trim((string) $valor);
                }
            }
        }
    }

    return '';
}

// Funcionalidad de la función: Exige un header Authorization Bearer válido o responde 401 deteniendo la petición.
function verificarToken(): array
{
    $encabezadoAuth = obtenerEncabezadoAuthorization();

    if ($encabezadoAuth === '' || stripos($encabezadoAuth, 'Bearer ') !== 0) {
        responderJson(401, [
            'mensaje' => 'No se envió un token de sesión válido.',
        ]);
    }

    $token = trim(substr($encabezadoAuth, 7));
    $datosToken = validarTokenJwt($token);

    if ($datosToken === null) {
        responderJson(401, [
            'mensaje' => 'Tu sesión expiró o el token es inválido. Inicia sesión nuevamente.',
        ]);
    }

    return $datosToken;
}
