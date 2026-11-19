<?php

// Funcionalidad de la función: Configura los encabezados CORS y JSON para Flutter móvil y Flutter Web.
function configurarEncabezadosHttp(): void
{
    header('Content-Type: application/json; charset=utf-8');
    header('Access-Control-Allow-Origin: *');
    header('Access-Control-Allow-Headers: Content-Type, Authorization');
    header('Access-Control-Allow-Methods: GET, POST, PATCH, PUT, DELETE, OPTIONS');

    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

// Funcionalidad de la función: Envía una respuesta JSON con código HTTP y finaliza la ejecución.
function responderJson(int $codigoHttp, array $datos): void
{
    http_response_code($codigoHttp);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

// Funcionalidad de la función: Lee y decodifica el cuerpo JSON enviado en peticiones POST o PATCH.
function leerCuerpoJson(): array
{
    $contenidoCrudo = file_get_contents('php://input');
    if ($contenidoCrudo === false || trim($contenidoCrudo) === '') {
        return [];
    }

    $decodificado = json_decode($contenidoCrudo, true);
    if (!is_array($decodificado)) {
        return [];
    }

    return $decodificado;
}

// Funcionalidad de la función: Convierte un valor DECIMAL de MySQL a número flotante o null.
function convertirDecimal(mixed $valor): ?float
{
    if ($valor === null || $valor === '') {
        return null;
    }
    return (float) $valor;
}

// Funcionalidad de la función: Formatea una fecha de MySQL en formato ISO 8601 o devuelve null si viene vacía.
function formatearFecha(?string $fecha): ?string
{
    if ($fecha === null || trim($fecha) === '') {
        return null;
    }

    $timestamp = strtotime($fecha);
    if ($timestamp === false) {
        return $fecha;
    }

    return gmdate('Y-m-d\TH:i:s\Z', $timestamp);
}

// Funcionalidad de la función: Convierte una fila de usuario de MySQL al formato público esperado por Flutter sin exponer la contraseña.
function formatearUsuarioPublico(array $fila): array
{
    $idRegistro = null;
    if ($fila['id_usuario_registro'] !== null) {
        $idRegistro = (int) $fila['id_usuario_registro'];
    }

    return [
        'id' => (int) $fila['id'],
        'user' => (string) $fila['user'],
        'nombre' => (string) $fila['nombre'],
        'email' => (string) $fila['email'],
        'id_rol' => (int) $fila['id_rol'],
        'nombre_rol' => (string) ($fila['nombre_rol'] ?? ''),
        'id_sucursal' => (int) $fila['id_sucursal'],
        'nombre_sucursal' => (string) ($fila['nombre_sucursal'] ?? ''),
        'activo' => (bool) $fila['activo'],
        'id_usuario_registro' => $idRegistro,
        'fecha_registro' => formatearFecha($fila['fecha_registro'] ?? null),
    ];
}

// Funcionalidad de la función: Consulta en MySQL las incidencias ligadas a un movimiento del kardex.
function consultarIncidenciasDeKardex(PDO $conexion, int $idKardex): array
{
    $consulta = '
        SELECT
            ki.id,
            ki.id_kardex,
            ki.id_tipo_incidencia,
            ti.nombre AS nombre_tipo_incidencia,
            ki.observaciones,
            ki.foto,
            ki.latitud,
            ki.longitud,
            ki.id_usuario,
            u.nombre AS nombre_usuario,
            ki.fecha_registro,
            ki.fecha_edicion
        FROM kardex_incidencias ki
        INNER JOIN tipos_incidencia ti ON ti.id = ki.id_tipo_incidencia
        INNER JOIN usuarios u ON u.id = ki.id_usuario
        WHERE ki.id_kardex = ?
        ORDER BY ki.fecha_registro DESC
    ';

    $sentencia = $conexion->prepare($consulta);
    $sentencia->execute([$idKardex]);
    $filas = $sentencia->fetchAll();

    $lista = [];
    for ($i = 0; $i < count($filas); $i++) {
        $fila = $filas[$i];
        $lista[] = [
            'id' => (int) $fila['id'],
            'id_kardex' => (int) $fila['id_kardex'],
            'id_tipo_incidencia' => (int) $fila['id_tipo_incidencia'],
            'nombre_tipo_incidencia' => (string) ($fila['nombre_tipo_incidencia'] ?? ''),
            'observaciones' => (string) ($fila['observaciones'] ?? ''),
            'foto' => (string) ($fila['foto'] ?? ''),
            'latitud' => convertirDecimal($fila['latitud']),
            'longitud' => convertirDecimal($fila['longitud']),
            'id_usuario' => (int) $fila['id_usuario'],
            'nombre_usuario' => (string) ($fila['nombre_usuario'] ?? ''),
            'fecha_registro' => formatearFecha($fila['fecha_registro'] ?? null),
            'fecha_edicion' => formatearFecha($fila['fecha_edicion'] ?? null),
        ];
    }

    return $lista;
}

// Funcionalidad de la función: Formatea una fila del kardex de MySQL junto con su lista de incidencias.
function formatearFilaKardex(PDO $conexion, array $fila): array
{
    $idKardex = (int) $fila['id'];
    $incidencias = consultarIncidenciasDeKardex($conexion, $idKardex);

    return [
        'id' => $idKardex,
        'folio' => (string) $fila['folio'],
        'id_cliente' => (int) $fila['id_cliente'],
        'nombre_cliente' => (string) ($fila['nombre_cliente'] ?? ''),
        'id_sucursal' => (int) $fila['id_sucursal'],
        'nombre_sucursal' => (string) ($fila['nombre_sucursal'] ?? ''),
        'tipo_movimiento' => (string) $fila['tipo_movimiento'],
        'id_tipo_unidad' => (int) $fila['id_tipo_unidad'],
        'nombre_tipo_unidad' => (string) ($fila['nombre_tipo_unidad'] ?? ''),
        'cantidad' => (int) $fila['cantidad'],
        'transportista' => (string) $fila['transportista'],
        'anden' => (string) $fila['anden'],
        'estatus' => (string) $fila['estatus'],
        'latitud' => convertirDecimal($fila['latitud']),
        'longitud' => convertirDecimal($fila['longitud']),
        'foto_url' => (string) ($fila['foto_url'] ?? ''),
        'observaciones' => (string) ($fila['observaciones'] ?? ''),
        'id_usuario' => (int) $fila['id_usuario'],
        'nombre_usuario' => (string) ($fila['nombre_usuario'] ?? ''),
        'total_incidencias' => count($incidencias),
        'incidencias' => $incidencias,
        'fecha_registro' => formatearFecha($fila['fecha_registro'] ?? null),
        'fecha_actualizacion' => formatearFecha($fila['fecha_actualizacion'] ?? null),
    ];
}
