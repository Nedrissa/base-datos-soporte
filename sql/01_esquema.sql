-- Base de datos nueva de demostración. No elimina bases ni tablas existentes.
-- MySQL 8.0.16+ / MariaDB 10.6+. Caracteres y fechas coherentes entre motores.
CREATE DATABASE IF NOT EXISTS soporte_demo_portfolio
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE soporte_demo_portfolio;
SET time_zone = '+00:00';

CREATE TABLE clientes (
  id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(80) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  CONSTRAINT chk_cliente_nombre CHECK (CHAR_LENGTH(TRIM(nombre)) > 0)
) ENGINE=InnoDB;

CREATE TABLE agentes (
  id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(80) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  CONSTRAINT chk_agente_nombre CHECK (CHAR_LENGTH(TRIM(nombre)) > 0)
) ENGINE=InnoDB;

CREATE TABLE categorias (
  id SMALLINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  nombre VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE incidencias (
  id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  asunto VARCHAR(120) NOT NULL,
  descripcion TEXT NOT NULL,
  cliente_id INT UNSIGNED NOT NULL,
  categoria_id SMALLINT UNSIGNED NOT NULL,
  agente_id INT UNSIGNED NULL,
  prioridad VARCHAR(10) NOT NULL DEFAULT 'media',
  estado VARCHAR(12) NOT NULL DEFAULT 'abierta',
  creada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  resuelta_en DATETIME NULL,
  CONSTRAINT fk_incidencia_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE RESTRICT,
  CONSTRAINT fk_incidencia_categoria FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE RESTRICT,
  CONSTRAINT fk_incidencia_agente FOREIGN KEY (agente_id) REFERENCES agentes(id) ON DELETE RESTRICT,
  CONSTRAINT chk_asunto CHECK (CHAR_LENGTH(TRIM(asunto)) > 0),
  CONSTRAINT chk_descripcion CHECK (CHAR_LENGTH(TRIM(descripcion)) > 0),
  CONSTRAINT chk_prioridad CHECK (prioridad IN ('alta','media','baja')),
  CONSTRAINT chk_estado CHECK (estado IN ('abierta','en_curso','resuelta')),
  CONSTRAINT chk_actualizacion CHECK (actualizada_en >= creada_en),
  CONSTRAINT chk_resolucion CHECK (
    (estado = 'resuelta' AND resuelta_en IS NOT NULL AND resuelta_en >= creada_en AND actualizada_en >= resuelta_en)
    OR (estado <> 'resuelta' AND resuelta_en IS NULL)
  ),
  INDEX idx_bandeja (estado, prioridad, creada_en),
  INDEX idx_cliente_fecha (cliente_id, creada_en),
  INDEX idx_agente_estado (agente_id, estado)
) ENGINE=InnoDB;

CREATE TABLE historial (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  incidencia_id INT UNSIGNED NOT NULL,
  agente_id INT UNSIGNED NULL,
  tipo VARCHAR(15) NOT NULL,
  detalle VARCHAR(1000) NOT NULL,
  creada_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_historial_incidencia FOREIGN KEY (incidencia_id) REFERENCES incidencias(id) ON DELETE RESTRICT,
  CONSTRAINT fk_historial_agente FOREIGN KEY (agente_id) REFERENCES agentes(id) ON DELETE RESTRICT,
  CONSTRAINT chk_tipo CHECK (tipo IN ('creacion','cambio_estado','nota')),
  CONSTRAINT chk_detalle CHECK (CHAR_LENGTH(TRIM(detalle)) > 0),
  INDEX idx_historial_fecha (incidencia_id, creada_en, id)
) ENGINE=InnoDB;
