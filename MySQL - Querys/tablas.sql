-- Tablas

CREATE DATABASE IF NOT EXISTS practicas_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE practicas_db;

DROP TABLE IF EXISTS registros;
DROP TABLE IF EXISTS practicas;
DROP TABLE IF EXISTS empresas;
DROP TABLE IF EXISTS estudiantes;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(40) NOT NULL UNIQUE,
    clave CHAR(64) NOT NULL, -- SHA-256
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE estudiantes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    carnet VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    carrera VARCHAR(100),
    tipo_carrera VARCHAR(20) NOT NULL DEFAULT 'TECNICO',
    correo VARCHAR(100),
    telefono VARCHAR(20)
);

CREATE TABLE empresas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    contacto VARCHAR(100),
    correo VARCHAR(100),
    telefono VARCHAR(20),
    direccion VARCHAR(200)
);

CREATE TABLE practicas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    estudiante_id INT NOT NULL,
    empresa_id INT NOT NULL,
    tutor VARCHAR(100),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    horas_requeridas INT NOT NULL DEFAULT 480,
    estado ENUM('EN_CURSO','FINALIZADA','CANCELADA') NOT NULL DEFAULT 'EN_CURSO',
    FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id),
    FOREIGN KEY (empresa_id) REFERENCES empresas(id)
);

CREATE TABLE registros ( -- bitácora de horas
    id INT AUTO_INCREMENT PRIMARY KEY,
    practica_id INT NOT NULL,
    fecha DATE NOT NULL,
    horas DECIMAL(4,1) NOT NULL,
    actividad VARCHAR(500) NOT NULL,
    FOREIGN KEY (practica_id) REFERENCES practicas(id) ON DELETE CASCADE
);

CREATE TABLE ciclos_academicos(
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    activo BOOLEAN DEFAULT TRUE
);

CREATE TABLE documentos(
    id INT AUTO_INCREMENT PRIMARY KEY,
    practica_id INT NOT NULL,
    tipo_documento ENUM('CARTA_ENTENDIMIENTO', 'POLIZA_SEGURO', 'INFORME_CLAVE', 'INFORME_FINAL', 'CARTA_APROBACION') NOT NULL,
    nombre_archivo VARCHAR(255) NOT NULL,
    ruta_archivo VARCHAR(500),
    fecha_subida TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('PENDIENTE', 'APROBADO', 'RECHAZADO') DEFAULT 'PENDIENTE',
    observaciones TEXT,
    FOREIGN KEY (practica_id) REFERENCES practicas(id) ON DELETE CASCADE
);

CREATE TABLE evaluaciones(
    id INT AUTO_INCREMENT PRIMARY KEY,
    practica_id INT NOT NULL,
    tipo_evaluacion ENUM('PARCIAL', 'FINAL') NOT NULL,
    nota DECIMAL(10,2) NOT NULL,
    comentarios TEXT,
    fecha_evaluacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (practica_id) REFERENCES practicas(id) ON DELETE CASCADE
);


ALTER TABLE practicas ADD COLUMN ciclo_id INT NULL;
ALTER TABLE estudiantes MODIFY COLUMN tipo_carrera VARCHAR(20) NOT NULL DEFAULT 'TECNICO';
ALTER TABLE estudiantes ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE empresas ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE practicas ADD COLUMN activo BOOLEAN NOT NULL DEFAULT TRUE;