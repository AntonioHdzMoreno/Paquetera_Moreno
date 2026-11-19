-- =============================================================================
-- Base de Datos: Paquetería Moreno (Compatible con MySQL 5.7+ / Laragon)
-- Incluye: 8 tablas relacionales (PK / FK) + datos iniciales de prueba
-- Contraseña de todos los usuarios de prueba: 123456 (cifrada con bcrypt)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS paqueteria_moreno
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE paqueteria_moreno;

-- 1. Tabla catálogo: roles
CREATE TABLE IF NOT EXISTS roles (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(255) NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_roles_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Tabla catálogo: sucursales
CREATE TABLE IF NOT EXISTS sucursales (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  ciudad VARCHAR(100) NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_sucursales_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Tabla: usuarios (inicio de sesión con "user" y "password" con hash bcrypt)
CREATE TABLE IF NOT EXISTS usuarios (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user` VARCHAR(50) NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  email VARCHAR(150) NOT NULL,
  password VARCHAR(255) NOT NULL,
  id_rol TINYINT UNSIGNED NOT NULL,
  id_sucursal TINYINT UNSIGNED NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  id_usuario_registro INT UNSIGNED NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_usuarios_user (`user`),
  UNIQUE KEY uk_usuarios_email (email),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (id_rol) REFERENCES roles (id),
  CONSTRAINT fk_usuarios_sucursal FOREIGN KEY (id_sucursal) REFERENCES sucursales (id),
  CONSTRAINT fk_usuarios_registro FOREIGN KEY (id_usuario_registro) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Tabla: clientes
CREATE TABLE IF NOT EXISTS clientes (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(150) NOT NULL,
  direccion VARCHAR(255) NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Tabla catálogo: tipo_unidad (Paquete, Caja, Tarima, Sobre)
CREATE TABLE IF NOT EXISTS tipo_unidad (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(255) NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_tipo_unidad_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Tabla: kardex (movimientos de entrada y salida en bodega)
CREATE TABLE IF NOT EXISTS kardex (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  folio VARCHAR(50) NOT NULL,
  id_cliente INT UNSIGNED NOT NULL,
  id_sucursal TINYINT UNSIGNED NOT NULL,
  tipo_movimiento VARCHAR(20) NOT NULL DEFAULT 'Entrada',
  id_tipo_unidad TINYINT UNSIGNED NOT NULL,
  cantidad INT UNSIGNED NOT NULL DEFAULT 1,
  transportista VARCHAR(120) NOT NULL,
  anden VARCHAR(60) NOT NULL,
  estatus VARCHAR(30) NOT NULL DEFAULT 'Pendiente',
  latitud DECIMAL(10, 7) NULL,
  longitud DECIMAL(10, 7) NULL,
  foto_url VARCHAR(255) NULL,
  observaciones TEXT NULL,
  id_usuario INT UNSIGNED NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_kardex_folio (folio),
  CONSTRAINT fk_kardex_cliente FOREIGN KEY (id_cliente) REFERENCES clientes (id),
  CONSTRAINT fk_kardex_sucursal FOREIGN KEY (id_sucursal) REFERENCES sucursales (id),
  CONSTRAINT fk_kardex_tipo_unidad FOREIGN KEY (id_tipo_unidad) REFERENCES tipo_unidad (id),
  CONSTRAINT fk_kardex_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Tabla catálogo: tipos_incidencia
CREATE TABLE IF NOT EXISTS tipos_incidencia (
  id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(80) NOT NULL,
  descripcion VARCHAR(255) NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_tipos_incidencia_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Tabla: kardex_incidencias (relación 1:N con kardex)
CREATE TABLE IF NOT EXISTS kardex_incidencias (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_kardex INT UNSIGNED NOT NULL,
  id_tipo_incidencia TINYINT UNSIGNED NOT NULL,
  observaciones TEXT NOT NULL,
  foto VARCHAR(255) NULL,
  latitud DECIMAL(10, 7) NULL,
  longitud DECIMAL(10, 7) NULL,
  id_usuario INT UNSIGNED NOT NULL,
  fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  fecha_edicion DATETIME NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_incidencias_kardex FOREIGN KEY (id_kardex) REFERENCES kardex (id),
  CONSTRAINT fk_incidencias_tipo FOREIGN KEY (id_tipo_incidencia) REFERENCES tipos_incidencia (id),
  CONSTRAINT fk_incidencias_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- INSERTS DE PRUEBA (CATÁLOGOS Y DATOS INICIALES)
-- =============================================================================

-- Roles (tipos de usuario)
INSERT INTO roles (id, nombre, descripcion) VALUES
  (1, 'Administrador', 'Acceso total al sistema y administración de usuarios.'),
  (2, 'Supervisor', 'Supervisa andenes, libera mercancía y valida incidencias.'),
  (3, 'Operador', 'Registra entradas, salidas y evidencias en piso de bodega.');

-- Sucursales
INSERT INTO sucursales (id, nombre, ciudad, activo) VALUES
  (1, 'CEDIS Guadalajara', 'Guadalajara, Jal.', 1),
  (2, 'CEDIS Monterrey', 'Monterrey, N.L.', 1);

-- Usuarios de prueba (clave original de los 3: "123456", cifrada con bcrypt cost 10)
INSERT INTO usuarios (id, `user`, nombre, email, password, id_rol, id_sucursal, activo, id_usuario_registro) VALUES
  (1, 'admin', 'Antonio Hernández', 'admin@moreno.com', '$2b$10$JSV9HAIUTJFvmvk84dHtyePosgz5DofT6zasp138jtoJTjop02aIq', 1, 1, 1, NULL),
  (2, 'cmendoza', 'Carlos Mendoza', 'operador@moreno.com', '$2b$10$89QOhTGPgL.J7xb7aB0a9uevdswDoAQ7njefdvyDVzZ.OK3pmPCZS', 3, 1, 1, 1),
  (3, 'lramirez', 'Laura Ramírez', 'supervisor@moreno.com', '$2b$10$uPS0zZQP4KGqIHIhApHopeks635EmQhqkfwvgnyYldcvBmzXyux.C', 2, 1, 1, 1),
  (4, 'userpruebas', 'Usuario Pruebas', 'pruebas@moreno.com', '$2b$10$wTD0OgIV2MLMoigAv4W9h.YtFhvaF9zH1yB23MjbME2.EbrR7K4MO', 3, 1, 1, 1);

-- Clientes de prueba
INSERT INTO clientes (id, nombre, direccion, activo) VALUES
  (1, 'Refacciones del Norte', 'Av. Industrial 450, Guadalajara, Jal.', 1),
  (2, 'Distribuidora Occidente', 'Blvd. Lázaro Cárdenas 1200, Zapopan, Jal.', 1);

-- Tipos de unidad
INSERT INTO tipo_unidad (id, nombre, descripcion) VALUES
  (1, 'Paquete', 'Paquete individual con guía propia.'),
  (2, 'Caja', 'Caja estándar o consolidada.'),
  (3, 'Tarima', 'Tarima completa (pallet) para almacén 3PL.'),
  (4, 'Sobre', 'Documento o envío ligero en sobre sellado.');

-- Tipos de incidencia
INSERT INTO tipos_incidencia (id, nombre, descripcion) VALUES
  (1, 'Daño físico', 'Golpe, aplastamiento o rotura visible en el empaque.'),
  (2, 'Faltante', 'Cantidad recibida menor a la declarada en la guía.'),
  (3, 'Sello roto', 'Sello de seguridad violado o ausente al llegar al andén.'),
  (4, 'Etiqueta ilegible', 'Código de barras o guía dañada que impide lectura.');

-- Movimientos iniciales en kardex
INSERT INTO kardex (id, folio, id_cliente, id_sucursal, tipo_movimiento, id_tipo_unidad, cantidad, transportista, anden, estatus, latitud, longitud, foto_url, observaciones, id_usuario) VALUES
  (101, 'PM-2026-0101', 1, 1, 'Entrada', 3, 4, 'Transportes Bajío', 'Andén 03', 'Pendiente', NULL, NULL, '', 'Lote de 4 tarimas de refacciones automotrices.', 2),
  (102, 'PM-2026-0102', 2, 1, 'Entrada', 1, 1, 'Paquetería Express', 'Mostrador 01', 'Recibido', 20.6596980, -103.3496090, '', 'Paquete individual recibido con sello intacto.', 2),
  (103, 'PM-2026-0103', 1, 1, 'Entrada', 2, 6, 'Fletes Pacífico', 'Patio Norte', 'Con incidencia', 20.6601200, -103.3502100, '', 'Se detectó daño en empaque al descargar.', 2),
  (104, 'PM-2026-0104', 2, 1, 'Salida', 1, 2, 'Ruta Local 04', 'Andén 05', 'Liberado', 20.6591000, -103.3489000, '', 'Paquetes validados y liberados a reparto.', 3);

-- Incidencia inicial ligada al kardex 103
INSERT INTO kardex_incidencias (id, id_kardex, id_tipo_incidencia, observaciones, foto, latitud, longitud, id_usuario, fecha_edicion) VALUES
  (1, 103, 1, 'Caja lateral golpeada al descargar del tráiler en Patio Norte.', '', 20.6601200, -103.3502100, 2, NULL);
