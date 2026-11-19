const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');

const app = express();
const puerto = process.env.PORT || 3000;
const claveJwt = process.env.CLAVE_JWT || 'paqueteria_moreno_clave_dev_2026';

app.use(cors());
app.use(express.json());

// Pool de conexiones a MySQL (valores por defecto de Laragon)
const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'paqueteria_moreno',
  waitForConnections: true,
  connectionLimit: 10,
});

// Funcionalidad de la función: Convierte un valor DECIMAL de MySQL a número o null.
function convertirDecimal(valor) {
  if (valor === null || valor === undefined || valor === '') {
    return null;
  }
  return Number(valor);
}

// Funcionalidad de la función: Convierte un registro de usuario de MySQL a formato público sin contraseña.
function formatearUsuarioPublico(fila) {
  return {
    id: fila.id,
    user: fila.user,
    nombre: fila.nombre,
    email: fila.email,
    id_rol: fila.id_rol,
    nombre_rol: fila.nombre_rol || '',
    id_sucursal: fila.id_sucursal,
    nombre_sucursal: fila.nombre_sucursal || '',
    activo: Boolean(fila.activo),
    id_usuario_registro: fila.id_usuario_registro,
    fecha_registro: fila.fecha_registro,
  };
}

// Funcionalidad de la función: Consulta en MySQL las incidencias ligadas a un registro del kardex.
async function consultarIncidenciasDeKardex(idKardex) {
  const consulta = `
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
  `;

  const [filas] = await pool.execute(consulta, [idKardex]);
  const lista = [];

  for (let i = 0; i < filas.length; i++) {
    const fila = filas[i];
    lista.push({
      id: fila.id,
      id_kardex: fila.id_kardex,
      id_tipo_incidencia: fila.id_tipo_incidencia,
      nombre_tipo_incidencia: fila.nombre_tipo_incidencia || '',
      observaciones: fila.observaciones || '',
      foto: fila.foto || '',
      latitud: convertirDecimal(fila.latitud),
      longitud: convertirDecimal(fila.longitud),
      id_usuario: fila.id_usuario,
      nombre_usuario: fila.nombre_usuario || '',
      fecha_registro: fila.fecha_registro,
      fecha_edicion: fila.fecha_edicion,
    });
  }

  return lista;
}

// Funcionalidad de la función: Formatea una fila del kardex de MySQL junto con sus incidencias.
async function formatearFilaKardex(fila) {
  const incidencias = await consultarIncidenciasDeKardex(fila.id);

  return {
    id: fila.id,
    folio: fila.folio,
    id_cliente: fila.id_cliente,
    nombre_cliente: fila.nombre_cliente || '',
    id_sucursal: fila.id_sucursal,
    nombre_sucursal: fila.nombre_sucursal || '',
    tipo_movimiento: fila.tipo_movimiento,
    id_tipo_unidad: fila.id_tipo_unidad,
    nombre_tipo_unidad: fila.nombre_tipo_unidad || '',
    cantidad: fila.cantidad,
    transportista: fila.transportista,
    anden: fila.anden,
    estatus: fila.estatus,
    latitud: convertirDecimal(fila.latitud),
    longitud: convertirDecimal(fila.longitud),
    foto_url: fila.foto_url || '',
    observaciones: fila.observaciones || '',
    id_usuario: fila.id_usuario,
    nombre_usuario: fila.nombre_usuario || '',
    total_incidencias: incidencias.length,
    incidencias: incidencias,
    fecha_registro: fila.fecha_registro,
    fecha_actualizacion: fila.fecha_actualizacion,
  };
}

// Funcionalidad de la función: Verifica el header Authorization Bearer y valida el token JWT.
function verificarToken(req, res, next) {
  const encabezadoAuth = req.headers.authorization;

  if (!encabezadoAuth || !encabezadoAuth.startsWith('Bearer ')) {
    return res.status(401).json({
      mensaje: 'No se envió un token de sesión válido.',
    });
  }

  const token = encabezadoAuth.substring(7).trim();

  try {
    const datosToken = jwt.verify(token, claveJwt);
    req.usuarioToken = datosToken;
    return next();
  } catch (error) {
    return res.status(401).json({
      mensaje: 'Tu sesión expiró o el token es inválido. Inicia sesión nuevamente.',
    });
  }
}

// Funcionalidad de la función: Verifica que el servidor API y la conexión a MySQL respondan correctamente.
async function responderSalud(req, res) {
  try {
    await pool.query('SELECT 1');
    return res.status(200).json({
      ok: true,
      servicio: 'API Paquetería Moreno',
      base_datos: 'MySQL conectada',
      fecha: new Date().toISOString(),
    });
  } catch (error) {
    return res.status(500).json({
      ok: false,
      mensaje: 'Error al conectar con MySQL.',
    });
  }
}

// Funcionalidad de la función: Busca al usuario por "user", compara la clave con bcrypt y genera un JWT.
async function manejarLogin(req, res) {
  const user = (req.body.user || '').trim();
  const password = (req.body.password || '').trim();

  if (user === '' || password === '') {
    return res.status(400).json({
      mensaje: 'Debes ingresar usuario y contraseña.',
    });
  }

  try {
    const consulta = `
      SELECT
        u.id,
        u.\`user\`,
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
      WHERE LOWER(u.\`user\`) = LOWER(?)
      LIMIT 1
    `;

    const [filas] = await pool.execute(consulta, [user]);

    if (filas.length === 0) {
      return res.status(401).json({
        mensaje: 'Usuario o contraseña incorrectos.',
      });
    }

    const usuarioEncontrado = filas[0];
    const claveValida = await bcrypt.compare(password, usuarioEncontrado.password);

    if (!claveValida) {
      return res.status(401).json({
        mensaje: 'Usuario o contraseña incorrectos.',
      });
    }

    if (!usuarioEncontrado.activo) {
      return res.status(403).json({
        mensaje: 'Este usuario está desactivado. Contacta al supervisor.',
      });
    }

    const token = jwt.sign(
      {
        id: usuarioEncontrado.id,
        user: usuarioEncontrado.user,
        id_rol: usuarioEncontrado.id_rol,
      },
      claveJwt,
      { expiresIn: '8h' }
    );

    return res.status(200).json({
      mensaje: 'Inicio de sesión exitoso.',
      token: token,
      usuario: formatearUsuarioPublico(usuarioEncontrado),
    });
  } catch (error) {
    console.error('Error en manejarLogin:', error.message);
    return res.status(500).json({
      mensaje: 'Error interno al intentar iniciar sesión.',
    });
  }
}

// Funcionalidad de la función: Consulta en MySQL el perfil del usuario autenticado usando su JWT.
async function manejarPerfil(req, res) {
  try {
    const consulta = `
      SELECT
        u.id,
        u.\`user\`,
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
    `;

    const [filas] = await pool.execute(consulta, [req.usuarioToken.id]);

    if (filas.length === 0) {
      return res.status(401).json({
        mensaje: 'Usuario de sesión no encontrado.',
      });
    }

    return res.status(200).json({
      usuario: formatearUsuarioPublico(filas[0]),
    });
  } catch (error) {
    console.error('Error en manejarPerfil:', error.message);
    return res.status(500).json({
      mensaje: 'Error al consultar el perfil del usuario.',
    });
  }
}

// Funcionalidad de la función: Devuelve los catálogos desde MySQL para selectores de la app.
async function manejarCatalogos(req, res) {
  try {
    const [roles] = await pool.query('SELECT * FROM roles ORDER BY id ASC');
    const [sucursales] = await pool.query('SELECT * FROM sucursales WHERE activo = 1 ORDER BY id ASC');
    const [clientes] = await pool.query('SELECT * FROM clientes WHERE activo = 1 ORDER BY nombre ASC');
    const [tipoUnidad] = await pool.query('SELECT * FROM tipo_unidad ORDER BY id ASC');
    const [tiposIncidencia] = await pool.query('SELECT * FROM tipos_incidencia ORDER BY id ASC');

    return res.status(200).json({
      roles: roles,
      sucursales: sucursales,
      clientes: clientes,
      tipo_unidad: tipoUnidad,
      tipos_incidencia: tiposIncidencia,
    });
  } catch (error) {
    console.error('Error en manejarCatalogos:', error.message);
    return res.status(500).json({
      mensaje: 'Error al consultar los catálogos.',
    });
  }
}

// Funcionalidad de la función: Devuelve el listado de movimientos del kardex con filtro opcional por estatus.
async function manejarObtenerKardex(req, res) {
  const filtroEstatus = (req.query.estatus || '').trim();

  try {
    let consulta = `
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
    `;

    const parametros = [];
    if (filtroEstatus !== '' && filtroEstatus !== 'Todas') {
      consulta = consulta + ' WHERE k.estatus = ?';
      parametros.push(filtroEstatus);
    }

    consulta = consulta + ' ORDER BY k.fecha_registro DESC';

    const [filas] = await pool.execute(consulta, parametros);
    const resultado = [];

    for (let i = 0; i < filas.length; i++) {
      const formateado = await formatearFilaKardex(filas[i]);
      resultado.push(formateado);
    }

    return res.status(200).json({
      kardex: resultado,
    });
  } catch (error) {
    console.error('Error en manejarObtenerKardex:', error.message);
    return res.status(500).json({
      mensaje: 'Error al consultar el kardex.',
    });
  }
}

// Funcionalidad de la función: Devuelve un registro específico del kardex con sus incidencias.
async function manejarDetalleKardex(req, res) {
  const idKardex = parseInt(req.params.id, 10);

  try {
    const consulta = `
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
    `;

    const [filas] = await pool.execute(consulta, [idKardex]);

    if (filas.length === 0) {
      return res.status(404).json({
        mensaje: 'No se encontró el registro en kardex.',
      });
    }

    const detalle = await formatearFilaKardex(filas[0]);
    return res.status(200).json({
      kardex: detalle,
    });
  } catch (error) {
    console.error('Error en manejarDetalleKardex:', error.message);
    return res.status(500).json({
      mensaje: 'Error al consultar el detalle del kardex.',
    });
  }
}

// Funcionalidad de la función: Actualiza estatus, GPS, foto y observaciones de un movimiento en MySQL.
async function manejarActualizarKardex(req, res) {
  const idKardex = parseInt(req.params.id, 10);

  try {
    const [existentes] = await pool.execute('SELECT * FROM kardex WHERE id = ? LIMIT 1', [idKardex]);

    if (existentes.length === 0) {
      return res.status(404).json({
        mensaje: 'No se encontró el registro en kardex.',
      });
    }

    const actual = existentes[0];
    const nuevoEstatus = req.body.estatus !== undefined ? req.body.estatus : actual.estatus;
    const nuevasObservaciones =
      req.body.observaciones !== undefined ? req.body.observaciones : actual.observaciones;
    const nuevaLatitud = req.body.latitud !== undefined ? req.body.latitud : actual.latitud;
    const nuevaLongitud = req.body.longitud !== undefined ? req.body.longitud : actual.longitud;
    const nuevaFotoUrl = req.body.foto_url !== undefined ? req.body.foto_url : actual.foto_url;

    const consultaUpdate = `
      UPDATE kardex
      SET estatus = ?, observaciones = ?, latitud = ?, longitud = ?, foto_url = ?, fecha_actualizacion = NOW()
      WHERE id = ?
    `;

    await pool.execute(consultaUpdate, [
      nuevoEstatus,
      nuevasObservaciones,
      nuevaLatitud,
      nuevaLongitud,
      nuevaFotoUrl,
      idKardex,
    ]);

    return await manejarDetalleKardex(req, res);
  } catch (error) {
    console.error('Error en manejarActualizarKardex:', error.message);
    return res.status(500).json({
      mensaje: 'Error al actualizar el registro del kardex.',
    });
  }
}

// Funcionalidad de la función: Inserta una nueva incidencia en MySQL y marca el kardex con incidencia.
async function manejarCrearIncidencia(req, res) {
  const idKardex = parseInt(req.params.id, 10);
  const idTipoIncidencia = parseInt(req.body.id_tipo_incidencia, 10);
  const observaciones = (req.body.observaciones || '').trim();
  const foto = req.body.foto || '';
  const latitud = req.body.latitud !== undefined ? req.body.latitud : null;
  const longitud = req.body.longitud !== undefined ? req.body.longitud : null;

  if (Number.isNaN(idTipoIncidencia) || observaciones === '') {
    return res.status(400).json({
      mensaje: 'Debes seleccionar un tipo de incidencia y escribir observaciones.',
    });
  }

  try {
    const [kardexFilas] = await pool.execute('SELECT id FROM kardex WHERE id = ? LIMIT 1', [idKardex]);
    if (kardexFilas.length === 0) {
      return res.status(404).json({
        mensaje: 'No se encontró el registro en kardex.',
      });
    }

    const consultaInsert = `
      INSERT INTO kardex_incidencias
        (id_kardex, id_tipo_incidencia, observaciones, foto, latitud, longitud, id_usuario)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `;

    const [resultadoInsert] = await pool.execute(consultaInsert, [
      idKardex,
      idTipoIncidencia,
      observaciones,
      foto,
      latitud,
      longitud,
      req.usuarioToken.id,
    ]);

    await pool.execute(
      "UPDATE kardex SET estatus = 'Con incidencia', fecha_actualizacion = NOW() WHERE id = ?",
      [idKardex]
    );

    const incidencias = await consultarIncidenciasDeKardex(idKardex);

    return res.status(201).json({
      mensaje: 'Incidencia registrada correctamente.',
      id_incidencia: resultadoInsert.insertId,
      incidencias: incidencias,
    });
  } catch (error) {
    console.error('Error en manejarCrearIncidencia:', error.message);
    return res.status(500).json({
      mensaje: 'Error al guardar la incidencia en MySQL.',
    });
  }
}

// Funcionalidad de la función: Modifica observaciones, foto o ubicación de una incidencia y actualiza fecha_edicion.
async function manejarEditarIncidencia(req, res) {
  const idIncidencia = parseInt(req.params.id, 10);

  try {
    const [existentes] = await pool.execute(
      'SELECT * FROM kardex_incidencias WHERE id = ? LIMIT 1',
      [idIncidencia]
    );

    if (existentes.length === 0) {
      return res.status(404).json({
        mensaje: 'No se encontró la incidencia solicitada.',
      });
    }

    const actual = existentes[0];
    const nuevoTipo =
      req.body.id_tipo_incidencia !== undefined
        ? parseInt(req.body.id_tipo_incidencia, 10)
        : actual.id_tipo_incidencia;
    const nuevasObservaciones =
      req.body.observaciones !== undefined ? req.body.observaciones : actual.observaciones;
    const nuevaFoto = req.body.foto !== undefined ? req.body.foto : actual.foto;
    const nuevaLatitud = req.body.latitud !== undefined ? req.body.latitud : actual.latitud;
    const nuevaLongitud = req.body.longitud !== undefined ? req.body.longitud : actual.longitud;

    const consultaUpdate = `
      UPDATE kardex_incidencias
      SET id_tipo_incidencia = ?, observaciones = ?, foto = ?, latitud = ?, longitud = ?, fecha_edicion = NOW()
      WHERE id = ?
    `;

    await pool.execute(consultaUpdate, [
      nuevoTipo,
      nuevasObservaciones,
      nuevaFoto,
      nuevaLatitud,
      nuevaLongitud,
      idIncidencia,
    ]);

    return res.status(200).json({
      mensaje: 'Incidencia editada correctamente.',
    });
  } catch (error) {
    console.error('Error en manejarEditarIncidencia:', error.message);
    return res.status(500).json({
      mensaje: 'Error al editar la incidencia.',
    });
  }
}

app.get('/api/salud', responderSalud);
app.post('/api/login', manejarLogin);
app.get('/api/perfil', verificarToken, manejarPerfil);
app.get('/api/catalogos', verificarToken, manejarCatalogos);
app.get('/api/kardex', verificarToken, manejarObtenerKardex);
app.get('/api/kardex/:id', verificarToken, manejarDetalleKardex);
app.patch('/api/kardex/:id', verificarToken, manejarActualizarKardex);
app.post('/api/kardex/:id/incidencias', verificarToken, manejarCrearIncidencia);
app.patch('/api/incidencias/:id', verificarToken, manejarEditarIncidencia);

// Funcionalidad de la función: Verifica conexión a MySQL e inicia el servidor HTTP.
async function iniciarServidor() {
  try {
    await pool.query('SELECT 1');
    console.log('Conexión a MySQL (paqueteria_moreno) establecida correctamente.');
    app.listen(puerto, () => {
      console.log('Servidor API Paquetería Moreno escuchando en http://localhost:' + puerto);
    });
  } catch (error) {
    console.error('No se pudo conectar a MySQL. Verifica que Laragon esté encendido:', error.message);
    process.exit(1);
  }
}

iniciarServidor();
