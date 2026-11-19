<?php
require_once __DIR__ . '/conexion.php';
require_once __DIR__ . '/jwt.php';
require_once __DIR__ . '/utilidades.php';

configurarEncabezadosHttp();

// Funcionalidad de la función: Verifica que la API PHP y la conexión a MySQL respondan correctamente.
function responderSalud(): void
{
    try {
        $conexion = obtenerConexion();
        $conexion->query('SELECT 1');

        responderJson(200, [
            'ok' => true,
            'servicio' => 'API Paquetería Moreno (PHP)',
            'base_datos' => 'MySQL conectada',
            'fecha' => gmdate('Y-m-d\TH:i:s\Z'),
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'ok' => false,
            'mensaje' => 'Error al conectar con MySQL.',
        ]);
    }
}

// Funcionalidad de la función: Busca al usuario por "user", valida su clave con bcrypt y devuelve un token JWT.
function manejarLogin(): void
{
    $cuerpo = leerCuerpoJson();
    $user = trim((string) ($cuerpo['user'] ?? ''));
    $password = trim((string) ($cuerpo['password'] ?? ''));

    if ($user === '' || $password === '') {
        responderJson(400, [
            'mensaje' => 'Debes ingresar usuario y contraseña.',
        ]);
    }

    try {
        $conexion = obtenerConexion();
        $consulta = '
            SELECT
                u.id,
                u.`user`,
                u.nombre,
                u.email,
                u.password,
                u.id_rol,
                r.nombre AS nombre_rol,
                u.id_sucursal,
                s.nombre AS nombre_sucursal,
                u.activo,
                u.id_usuario_registro,
                u.fecha_registro
            FROM usuarios u
            INNER JOIN roles r ON r.id = u.id_rol
            INNER JOIN sucursales s ON s.id = u.id_sucursal
            WHERE LOWER(u.`user`) = LOWER(?)
            LIMIT 1
        ';

        $sentencia = $conexion->prepare($consulta);
        $sentencia->execute([$user]);
        $usuarioEncontrado = $sentencia->fetch();

        if (!$usuarioEncontrado) {
            responderJson(401, [
                'mensaje' => 'Usuario o contraseña incorrectos.',
            ]);
        }

        $claveValida = password_verify($password, (string) $usuarioEncontrado['password']);
        if (!$claveValida) {
            responderJson(401, [
                'mensaje' => 'Usuario o contraseña incorrectos.',
            ]);
        }

        if (!(bool) $usuarioEncontrado['activo']) {
            responderJson(403, [
                'mensaje' => 'Este usuario está desactivado. Contacta al supervisor.',
            ]);
        }

        $token = generarTokenJwt($usuarioEncontrado);

        responderJson(200, [
            'mensaje' => 'Inicio de sesión exitoso.',
            'token' => $token,
            'usuario' => formatearUsuarioPublico($usuarioEncontrado),
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error interno al intentar iniciar sesión.',
        ]);
    }
}

// Funcionalidad de la función: Consulta en MySQL el perfil del usuario autenticado usando el ID del token JWT.
function manejarPerfil(array $usuarioToken): void
{
    try {
        $conexion = obtenerConexion();
        $consulta = '
            SELECT
                u.id,
                u.`user`,
                u.nombre,
                u.email,
                u.id_rol,
                r.nombre AS nombre_rol,
                u.id_sucursal,
                s.nombre AS nombre_sucursal,
                u.activo,
                u.id_usuario_registro,
                u.fecha_registro
            FROM usuarios u
            INNER JOIN roles r ON r.id = u.id_rol
            INNER JOIN sucursales s ON s.id = u.id_sucursal
            WHERE u.id = ?
            LIMIT 1
        ';

        $sentencia = $conexion->prepare($consulta);
        $sentencia->execute([(int) $usuarioToken['id']]);
        $usuario = $sentencia->fetch();

        if (!$usuario) {
            responderJson(401, [
                'mensaje' => 'Usuario de sesión no encontrado.',
            ]);
        }

        responderJson(200, [
            'usuario' => formatearUsuarioPublico($usuario),
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al consultar el perfil del usuario.',
        ]);
    }
}

// Funcionalidad de la función: Devuelve los catálogos activos desde MySQL para selectores de la aplicación.
function manejarCatalogos(): void
{
    try {
        $conexion = obtenerConexion();

        $roles = $conexion->query('SELECT * FROM roles ORDER BY id ASC')->fetchAll();
        $sucursales = $conexion->query('SELECT * FROM sucursales WHERE activo = 1 ORDER BY id ASC')->fetchAll();
        $clientes = $conexion->query('SELECT * FROM clientes WHERE activo = 1 ORDER BY nombre ASC')->fetchAll();
        $tipoUnidad = $conexion->query('SELECT * FROM tipo_unidad ORDER BY id ASC')->fetchAll();
        $tiposIncidencia = $conexion->query('SELECT * FROM tipos_incidencia ORDER BY id ASC')->fetchAll();

        responderJson(200, [
            'roles' => $roles,
            'sucursales' => $sucursales,
            'clientes' => $clientes,
            'tipo_unidad' => $tipoUnidad,
            'tipos_incidencia' => $tiposIncidencia,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al consultar los catálogos.',
        ]);
    }
}

// Funcionalidad de la función: Devuelve el listado de movimientos del kardex con filtro opcional por estatus.
function manejarObtenerKardex(): void
{
    $filtroEstatus = trim((string) ($_GET['estatus'] ?? ''));

    try {
        $conexion = obtenerConexion();
        $consulta = '
            SELECT
                k.*,
                c.nombre AS nombre_cliente,
                s.nombre AS nombre_sucursal,
                tu.nombre AS nombre_tipo_unidad,
                u.nombre AS nombre_usuario
            FROM kardex k
            INNER JOIN clientes c ON c.id = k.id_cliente
            INNER JOIN sucursales s ON s.id = k.id_sucursal
            INNER JOIN tipo_unidad tu ON tu.id = k.id_tipo_unidad
            INNER JOIN usuarios u ON u.id = k.id_usuario
        ';

        $parametros = [];
        if ($filtroEstatus !== '' && $filtroEstatus !== 'Todas') {
            $consulta .= ' WHERE k.estatus = ?';
            $parametros[] = $filtroEstatus;
        }

        $consulta .= ' ORDER BY k.fecha_registro DESC';

        $sentencia = $conexion->prepare($consulta);
        $sentencia->execute($parametros);
        $filas = $sentencia->fetchAll();

        $resultado = [];
        for ($i = 0; $i < count($filas); $i++) {
            $resultado[] = formatearFilaKardex($conexion, $filas[$i]);
        }

        responderJson(200, [
            'kardex' => $resultado,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al consultar el kardex.',
        ]);
    }
}

// Funcionalidad de la función: Da de alta una nueva caja, tarima o paquete en la tabla kardex.
function manejarCrearKardex(array $usuarioToken): void
{
    $cuerpo = leerCuerpoJson();
    $folio = trim((string) ($cuerpo['folio'] ?? ''));
    $idCliente = isset($cuerpo['id_cliente']) ? (int) $cuerpo['id_cliente'] : 0;
    $idTipoUnidad = isset($cuerpo['id_tipo_unidad']) ? (int) $cuerpo['id_tipo_unidad'] : 0;
    $cantidad = isset($cuerpo['cantidad']) ? (int) $cuerpo['cantidad'] : 0;
    $tipoMovimiento = trim((string) ($cuerpo['tipo_movimiento'] ?? 'Entrada'));
    $transportista = trim((string) ($cuerpo['transportista'] ?? ''));
    $anden = trim((string) ($cuerpo['anden'] ?? ''));
    $estatus = trim((string) ($cuerpo['estatus'] ?? 'Pendiente'));
    $observaciones = trim((string) ($cuerpo['observaciones'] ?? ''));
    $fotoUrl = trim((string) ($cuerpo['foto_url'] ?? ''));
    $latitud = array_key_exists('latitud', $cuerpo) ? $cuerpo['latitud'] : null;
    $longitud = array_key_exists('longitud', $cuerpo) ? $cuerpo['longitud'] : null;

    if ($folio === '' || $idCliente <= 0 || $idTipoUnidad <= 0 || $cantidad <= 0 || $anden === '' || $transportista === '') {
        responderJson(400, [
            'mensaje' => 'Completa folio, cliente, tipo de unidad, cantidad, andén y transportista.',
        ]);
    }

    if ($tipoMovimiento !== 'Entrada' && $tipoMovimiento !== 'Salida') {
        $tipoMovimiento = 'Entrada';
    }

    if ($estatus === '') {
        $estatus = 'Pendiente';
    }

    try {
        $conexion = obtenerConexion();

        $sentenciaDuplicado = $conexion->prepare('SELECT id FROM kardex WHERE LOWER(folio) = LOWER(?) LIMIT 1');
        $sentenciaDuplicado->execute([$folio]);
        if ($sentenciaDuplicado->fetch()) {
            responderJson(409, [
                'mensaje' => 'Ya existe un movimiento registrado con el folio ' . $folio . '.',
            ]);
        }

        $idSucursal = isset($cuerpo['id_sucursal']) ? (int) $cuerpo['id_sucursal'] : 0;
        if ($idSucursal <= 0) {
            $sentenciaUsuario = $conexion->prepare('SELECT id_sucursal FROM usuarios WHERE id = ? LIMIT 1');
            $sentenciaUsuario->execute([(int) $usuarioToken['id']]);
            $filaUsuario = $sentenciaUsuario->fetch();
            $idSucursal = $filaUsuario ? (int) $filaUsuario['id_sucursal'] : 1;
        }

        $consultaInsert = '
            INSERT INTO kardex
                (folio, id_cliente, id_sucursal, tipo_movimiento, id_tipo_unidad, cantidad, transportista, anden, estatus, latitud, longitud, foto_url, observaciones, id_usuario)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ';

        $sentenciaInsert = $conexion->prepare($consultaInsert);
        $sentenciaInsert->execute([
            $folio,
            $idCliente,
            $idSucursal,
            $tipoMovimiento,
            $idTipoUnidad,
            $cantidad,
            $transportista,
            $anden,
            $estatus,
            $latitud,
            $longitud,
            $fotoUrl,
            $observaciones,
            (int) $usuarioToken['id'],
        ]);

        $idNuevo = (int) $conexion->lastInsertId();

        $consultaDetalle = '
            SELECT
                k.*,
                c.nombre AS nombre_cliente,
                s.nombre AS nombre_sucursal,
                tu.nombre AS nombre_tipo_unidad,
                u.nombre AS nombre_usuario
            FROM kardex k
            INNER JOIN clientes c ON c.id = k.id_cliente
            INNER JOIN sucursales s ON s.id = k.id_sucursal
            INNER JOIN tipo_unidad tu ON tu.id = k.id_tipo_unidad
            INNER JOIN usuarios u ON u.id = k.id_usuario
            WHERE k.id = ?
            LIMIT 1
        ';

        $sentenciaDetalle = $conexion->prepare($consultaDetalle);
        $sentenciaDetalle->execute([$idNuevo]);
        $filaNueva = $sentenciaDetalle->fetch();

        responderJson(201, [
            'mensaje' => 'Mercancía registrada en kardex correctamente.',
            'kardex' => $filaNueva ? formatearFilaKardex($conexion, $filaNueva) : null,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al registrar la mercancía en MySQL.',
        ]);
    }
}

// Funcionalidad de la función: Devuelve el historial general de las últimas incidencias registradas con filtro opcional por tipo.
function manejarObtenerIncidencias(): void
{
    $filtroTipo = isset($_GET['id_tipo_incidencia']) ? (int) $_GET['id_tipo_incidencia'] : 0;

    try {
        $conexion = obtenerConexion();
        $consulta = '
            SELECT
                ki.id,
                ki.id_kardex,
                k.folio AS folio_kardex,
                k.estatus AS estatus_kardex,
                k.anden,
                c.nombre AS nombre_cliente,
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
            INNER JOIN kardex k ON k.id = ki.id_kardex
            INNER JOIN clientes c ON c.id = k.id_cliente
            INNER JOIN tipos_incidencia ti ON ti.id = ki.id_tipo_incidencia
            INNER JOIN usuarios u ON u.id = ki.id_usuario
        ';

        $parametros = [];
        if ($filtroTipo > 0) {
            $consulta .= ' WHERE ki.id_tipo_incidencia = ?';
            $parametros[] = $filtroTipo;
        }

        $consulta .= ' ORDER BY ki.fecha_registro DESC';

        $sentencia = $conexion->prepare($consulta);
        $sentencia->execute($parametros);
        $filas = $sentencia->fetchAll();

        $lista = [];
        for ($i = 0; $i < count($filas); $i++) {
            $fila = $filas[$i];
            $lista[] = [
                'id' => (int) $fila['id'],
                'id_kardex' => (int) $fila['id_kardex'],
                'folio_kardex' => (string) ($fila['folio_kardex'] ?? ''),
                'estatus_kardex' => (string) ($fila['estatus_kardex'] ?? ''),
                'anden' => (string) ($fila['anden'] ?? ''),
                'nombre_cliente' => (string) ($fila['nombre_cliente'] ?? ''),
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

        responderJson(200, [
            'total' => count($lista),
            'incidencias' => $lista,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al consultar el historial de incidencias.',
        ]);
    }
}

// Funcionalidad de la función: Devuelve un registro específico del kardex junto con sus incidencias.
function manejarDetalleKardex(int $idKardex): void
{
    try {
        $conexion = obtenerConexion();
        $consulta = '
            SELECT
                k.*,
                c.nombre AS nombre_cliente,
                s.nombre AS nombre_sucursal,
                tu.nombre AS nombre_tipo_unidad,
                u.nombre AS nombre_usuario
            FROM kardex k
            INNER JOIN clientes c ON c.id = k.id_cliente
            INNER JOIN sucursales s ON s.id = k.id_sucursal
            INNER JOIN tipo_unidad tu ON tu.id = k.id_tipo_unidad
            INNER JOIN usuarios u ON u.id = k.id_usuario
            WHERE k.id = ?
            LIMIT 1
        ';

        $sentencia = $conexion->prepare($consulta);
        $sentencia->execute([$idKardex]);
        $fila = $sentencia->fetch();

        if (!$fila) {
            responderJson(404, [
                'mensaje' => 'No se encontró el registro en kardex.',
            ]);
        }

        $detalle = formatearFilaKardex($conexion, $fila);
        responderJson(200, [
            'kardex' => $detalle,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al consultar el detalle del kardex.',
        ]);
    }
}

// Funcionalidad de la función: Actualiza estatus, ubicación GPS, foto y observaciones de un movimiento en MySQL.
function manejarActualizarKardex(int $idKardex): void
{
    $cuerpo = leerCuerpoJson();

    try {
        $conexion = obtenerConexion();
        $sentenciaBuscar = $conexion->prepare('SELECT * FROM kardex WHERE id = ? LIMIT 1');
        $sentenciaBuscar->execute([$idKardex]);
        $actual = $sentenciaBuscar->fetch();

        if (!$actual) {
            responderJson(404, [
                'mensaje' => 'No se encontró el registro en kardex.',
            ]);
        }

        $nuevoEstatus = array_key_exists('estatus', $cuerpo) ? $cuerpo['estatus'] : $actual['estatus'];
        $nuevasObservaciones = array_key_exists('observaciones', $cuerpo) ? $cuerpo['observaciones'] : $actual['observaciones'];
        $nuevaLatitud = array_key_exists('latitud', $cuerpo) ? $cuerpo['latitud'] : $actual['latitud'];
        $nuevaLongitud = array_key_exists('longitud', $cuerpo) ? $cuerpo['longitud'] : $actual['longitud'];
        $nuevaFotoUrl = array_key_exists('foto_url', $cuerpo) ? $cuerpo['foto_url'] : $actual['foto_url'];

        $consultaUpdate = '
            UPDATE kardex
            SET estatus = ?, observaciones = ?, latitud = ?, longitud = ?, foto_url = ?, fecha_actualizacion = NOW()
            WHERE id = ?
        ';

        $sentenciaUpdate = $conexion->prepare($consultaUpdate);
        $sentenciaUpdate->execute([
            $nuevoEstatus,
            $nuevasObservaciones,
            $nuevaLatitud,
            $nuevaLongitud,
            $nuevaFotoUrl,
            $idKardex,
        ]);

        manejarDetalleKardex($idKardex);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al actualizar el registro del kardex.',
        ]);
    }
}

// Funcionalidad de la función: Inserta una nueva incidencia en MySQL y marca el movimiento del kardex con incidencia.
function manejarCrearIncidencia(int $idKardex, array $usuarioToken): void
{
    $cuerpo = leerCuerpoJson();
    $idTipoIncidencia = isset($cuerpo['id_tipo_incidencia']) ? (int) $cuerpo['id_tipo_incidencia'] : 0;
    $observaciones = trim((string) ($cuerpo['observaciones'] ?? ''));
    $foto = (string) ($cuerpo['foto'] ?? '');
    $latitud = array_key_exists('latitud', $cuerpo) ? $cuerpo['latitud'] : null;
    $longitud = array_key_exists('longitud', $cuerpo) ? $cuerpo['longitud'] : null;

    if ($idTipoIncidencia <= 0 || $observaciones === '') {
        responderJson(400, [
            'mensaje' => 'Debes seleccionar un tipo de incidencia y escribir observaciones.',
        ]);
    }

    try {
        $conexion = obtenerConexion();
        $sentenciaKardex = $conexion->prepare('SELECT id FROM kardex WHERE id = ? LIMIT 1');
        $sentenciaKardex->execute([$idKardex]);

        if (!$sentenciaKardex->fetch()) {
            responderJson(404, [
                'mensaje' => 'No se encontró el registro en kardex.',
            ]);
        }

        $consultaInsert = '
            INSERT INTO kardex_incidencias
                (id_kardex, id_tipo_incidencia, observaciones, foto, latitud, longitud, id_usuario)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ';

        $sentenciaInsert = $conexion->prepare($consultaInsert);
        $sentenciaInsert->execute([
            $idKardex,
            $idTipoIncidencia,
            $observaciones,
            $foto,
            $latitud,
            $longitud,
            (int) $usuarioToken['id'],
        ]);

        $idIncidencia = (int) $conexion->lastInsertId();

        $sentenciaUpdate = $conexion->prepare(
            "UPDATE kardex SET estatus = 'Con incidencia', fecha_actualizacion = NOW() WHERE id = ?"
        );
        $sentenciaUpdate->execute([$idKardex]);

        $incidencias = consultarIncidenciasDeKardex($conexion, $idKardex);

        responderJson(201, [
            'mensaje' => 'Incidencia registrada correctamente.',
            'id_incidencia' => $idIncidencia,
            'incidencias' => $incidencias,
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al guardar la incidencia en MySQL.',
        ]);
    }
}

// Funcionalidad de la función: Modifica observaciones, foto o ubicación de una incidencia existente y actualiza fecha_edicion.
function manejarEditarIncidencia(int $idIncidencia): void
{
    $cuerpo = leerCuerpoJson();

    try {
        $conexion = obtenerConexion();
        $sentenciaBuscar = $conexion->prepare('SELECT * FROM kardex_incidencias WHERE id = ? LIMIT 1');
        $sentenciaBuscar->execute([$idIncidencia]);
        $actual = $sentenciaBuscar->fetch();

        if (!$actual) {
            responderJson(404, [
                'mensaje' => 'No se encontró la incidencia solicitada.',
            ]);
        }

        $nuevoTipo = array_key_exists('id_tipo_incidencia', $cuerpo)
            ? (int) $cuerpo['id_tipo_incidencia']
            : (int) $actual['id_tipo_incidencia'];
        $nuevasObservaciones = array_key_exists('observaciones', $cuerpo)
            ? $cuerpo['observaciones']
            : $actual['observaciones'];
        $nuevaFoto = array_key_exists('foto', $cuerpo)
            ? $cuerpo['foto']
            : $actual['foto'];
        $nuevaLatitud = array_key_exists('latitud', $cuerpo)
            ? $cuerpo['latitud']
            : $actual['latitud'];
        $nuevaLongitud = array_key_exists('longitud', $cuerpo)
            ? $cuerpo['longitud']
            : $actual['longitud'];

        $consultaUpdate = '
            UPDATE kardex_incidencias
            SET id_tipo_incidencia = ?, observaciones = ?, foto = ?, latitud = ?, longitud = ?, fecha_edicion = NOW()
            WHERE id = ?
        ';

        $sentenciaUpdate = $conexion->prepare($consultaUpdate);
        $sentenciaUpdate->execute([
            $nuevoTipo,
            $nuevasObservaciones,
            $nuevaFoto,
            $nuevaLatitud,
            $nuevaLongitud,
            $idIncidencia,
        ]);

        responderJson(200, [
            'mensaje' => 'Incidencia editada correctamente.',
        ]);
    } catch (Throwable $error) {
        responderJson(500, [
            'mensaje' => 'Error al editar la incidencia.',
        ]);
    }
}

// Funcionalidad de la función: Extrae la ruta limpia del endpoint sin prefijo de carpeta ni prefijo /api.
function obtenerRutaNormalizada(): string
{
    $rutaCruda = (string) parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
    $carpetaScript = str_replace('\\', '/', dirname((string) ($_SERVER['SCRIPT_NAME'] ?? '/')));

    if ($carpetaScript !== '/' && $carpetaScript !== '.' && str_starts_with($rutaCruda, $carpetaScript)) {
        $rutaCruda = substr($rutaCruda, strlen($carpetaScript));
    }

    $rutaLimpia = '/' . trim($rutaCruda, '/');

    if ($rutaLimpia === '/index.php') {
        $rutaLimpia = '/';
    } elseif (str_starts_with($rutaLimpia, '/index.php/')) {
        $rutaLimpia = substr($rutaLimpia, strlen('/index.php'));
    }

    if ($rutaLimpia === '/api') {
        $rutaLimpia = '/';
    } elseif (str_starts_with($rutaLimpia, '/api/')) {
        $rutaLimpia = substr($rutaLimpia, strlen('/api'));
    }

    return $rutaLimpia;
}

// Funcionalidad de la función: Enruta cada petición HTTP hacia la función correspondiente de la API.
function enrutarPeticion(): void
{
    $metodo = strtoupper((string) ($_SERVER['REQUEST_METHOD'] ?? 'GET'));
    $ruta = obtenerRutaNormalizada();

    if ($metodo === 'GET' && ($ruta === '/salud' || $ruta === '/')) {
        responderSalud();
    }

    if ($metodo === 'POST' && $ruta === '/login') {
        manejarLogin();
    }

    if ($metodo === 'GET' && $ruta === '/perfil') {
        $usuarioToken = verificarToken();
        manejarPerfil($usuarioToken);
    }

    if ($metodo === 'GET' && $ruta === '/catalogos') {
        verificarToken();
        manejarCatalogos();
    }

    if ($metodo === 'GET' && $ruta === '/kardex') {
        verificarToken();
        manejarObtenerKardex();
    }

    if ($metodo === 'POST' && $ruta === '/kardex') {
        $usuarioToken = verificarToken();
        manejarCrearKardex($usuarioToken);
    }

    if ($metodo === 'GET' && $ruta === '/incidencias') {
        verificarToken();
        manejarObtenerIncidencias();
    }

    if (preg_match('#^/kardex/(\d+)$#', $ruta, $coincidencias)) {
        $idKardex = (int) $coincidencias[1];
        if ($metodo === 'GET') {
            verificarToken();
            manejarDetalleKardex($idKardex);
        }
        if ($metodo === 'PATCH') {
            verificarToken();
            manejarActualizarKardex($idKardex);
        }
    }

    if ($metodo === 'POST' && preg_match('#^/kardex/(\d+)/incidencias$#', $ruta, $coincidencias)) {
        $idKardex = (int) $coincidencias[1];
        $usuarioToken = verificarToken();
        manejarCrearIncidencia($idKardex, $usuarioToken);
    }

    if ($metodo === 'PATCH' && preg_match('#^/incidencias/(\d+)$#', $ruta, $coincidencias)) {
        $idIncidencia = (int) $coincidencias[1];
        verificarToken();
        manejarEditarIncidencia($idIncidencia);
    }

    responderJson(404, [
        'mensaje' => 'Ruta no encontrada en la API de Paquetería Moreno.',
    ]);
}

enrutarPeticion();
