use practicas_db;

-- Usuario del sistema: admin / Clave: admin123
INSERT INTO usuarios (usuario, clave, nombre) VALUES ('admin', SHA2('admin123',256), 'Administrador');

-- Datos de ejemplo
INSERT INTO estudiantes (carnet, nombre, carrera, correo, telefono) VALUES
('2021-0001', 'Ana Martínez', 'Ingeniería en Sistemas', 'ana@correo.com', '7000-0001'),
('2021-0002', 'Carlos Pérez', 'Ingeniería en Sistemas', 'carlos@correo.com', '7000-0002'),
('2021-0003', 'Lucía Gómez', 'Administración de Empresas', 'lucia@correo.com', '7000-0003');

INSERT INTO empresas (nombre, contacto, correo, telefono, direccion) VALUES
('TechSoluciones S.A.', 'Roberto Díaz', 'rdiaz@techsol.com', '2200-1000', 'San Salvador'),
('Banco Futuro', 'María López', 'mlopez@bancofuturo.com', '2200-2000', 'Santa Tecla');

INSERT INTO practicas (estudiante_id, empresa_id, tutor, fecha_inicio, horas_requeridas, estado) VALUES
(1, 1, 'Roberto Díaz', '2026-08-03', 480, 'EN_CURSO'),
(2, 2, 'María López', '2026-08-10', 480, 'EN_CURSO');

INSERT INTO registros (practica_id, fecha, horas, actividad) VALUES
(1, '2026-08-03', 8, 'Inducción y configuración del entorno de desarrollo.'),
(1, '2026-08-04', 8, 'Desarrollo de módulo de reportes.'),
(2, '2026-08-10', 6, 'Capacitación en procesos internos del banco.');



select * from estudiantes