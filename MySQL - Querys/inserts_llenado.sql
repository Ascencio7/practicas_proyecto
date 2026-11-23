-- Inserts de pruebas masivas

USE practicas_db;

-- 1. Insertar 25 Estudiantes (mezclando activos y algunos inactivos para probar las pestañas)

INSERT INTO estudiantes (carnet, nombre, carrera, tipo_carrera, correo, telefono, activo) VALUES
('478521', 'Ana Sofía Martínez', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'ana.martinez@email.com', '7000-0001', TRUE),
('054789', 'Carlos Alberto Pérez', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'carlos.perez@email.com', '7000-0002', TRUE),
('784512', 'Lucía Alejandra Gómez', 'Ingeniería en Software', 'Técnico (480 horas)', 'lucia.gomez@email.com', '7000-0003', TRUE),
('014527', 'José David Rivas', 'Ingeniería Industrial', 'Ingeniería (650 horas)', 'jose.rivas@email.com', '7000-0004', TRUE),
('784598', 'María Fernanda Menjívar', 'Licenciatura en Computación', 'Técnico (480 horas)', 'maria.menjivar@email.com', '7000-0005', TRUE),
('012445', 'Kevin Alexander Morales', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'kevin.morales@email.com', '7000-0006', TRUE),
('001444', 'Gabriela Nicole Flores', 'Mercadotecnia', 'Técnico (480 horas)', 'gabriela.flores@email.com', '7000-0007', TRUE),
('001014', 'Daniel Enrique Castro', 'Ingeniería Civil', 'Ingeniería (650 horas)', 'daniel.castro@email.com', '7000-0008', TRUE),
('047851', 'Valeria Beatriz Sermeño', 'Administración de Empresas', 'Técnico (480 horas)', 'valeria.sermeno@email.com', '7000-0009', TRUE),
('789241', 'Diego Armando Ramirez', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'diego.ramirez@email.com', '7000-0010', TRUE),
('098852', 'Beatriz Adriana Cerna', 'Diseño Gráfico', 'Técnico (480 horas)', 'beatriz.cerna@email.com', '7000-0011', TRUE),
('785444', 'Francisco Javier Portillo', 'Ingeniería Industrial', 'Ingeniería (650 horas)', 'francisco.portillo@email.com', '7000-0012', TRUE),
('785455', 'Saraí Abigail Orellana', 'Contaduría Pública', 'Técnico (480 horas)', 'sarai.orellana@email.com', '7000-0013', TRUE),
('782000', 'Roberto Carlos Mendoza', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'roberto.mendoza@email.com', '7000-0014', TRUE),
('656524', 'Paola Michelle Granados', 'Administración de Empresas', 'Técnico (480 horas)', 'paola.granados@email.com', '7000-0015', TRUE),
('011118', 'Héctor Manuel Landaverde', 'Ingeniería Eléctrica', 'Ingeniería (650 horas)', 'hector.landaverde@email.com', '7000-0016', TRUE),
('451014', 'Andrea Stephanie Alfaro', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'andrea.alfaro@email.com', '7000-0017', TRUE),
('788991', 'Mauricio Ernesto Pinto', 'Licenciatura en Computación', 'Técnico (480 horas)', 'mauricio.pinto@email.com', '7000-0018', TRUE),
('001454', 'Karla Esmeralda Galdámez', 'Mercadotecnia', 'Técnico (480 horas)', 'karla.galdamez@email.com', '7000-0019', TRUE),
('001214', 'Oscar Eduardo Meléndez', 'Ingeniería Civil', 'Ingeniería (650 horas)', 'oscar.melendez@email.com', '7000-0020', TRUE),
-- Estudiantes inactivos de prueba (para la pestaña de Inactivos)
('214780', 'Claudia María Vides', 'Ingeniería Industrial', 'Ingeniería (650 horas)', 'claudia.vides@email.com', '7000-0021', FALSE),
('321147', 'Jorge Luis Quijano', 'Ingeniería en Software', 'Técnico (480 horas)', 'jorge.quijano@email.com', '7000-0022', FALSE),
('780112', 'Tatiana Lizeth Zelaya', 'Contaduría Pública', 'Técnico (480 horas)', 'tatiana.zelaya@email.com', '7000-0023', FALSE),
('012011', 'Guillermo Enrique Cruz', 'Ingeniería en Sistemas', 'Técnico (480 horas)', 'guillermo.cruz@email.com', '7000-0024', FALSE),
('002154', 'Roxana Marisol Salguero', 'Diseño Gráfico', 'Técnico (480 horas)', 'roxana.salguero@email.com', '7000-0025', FALSE);

-- 2. Insertar 25 Empresas de prueba (incluyendo algunas inactivas)
INSERT INTO empresas (nombre, contacto, correo, telefono, direccion, activo) VALUES
('Tigo El Salvador', 'Lic. Carlos Mendoza', 'rrhh@tigo.com.sv', '2212-0001', 'Boulevard de Los Héroes, San Salvador', TRUE),
('Banco Agrícola', 'Ing. Marta Sánchez', 'talento@bancoagricola.com', '2212-0002', 'Km 11 Carretera al Puerto de La Libertad', TRUE),
('NeoNet Technologies', 'Licda. Sofia Arévalo', 'contacto@neonet.com', '2212-0003', 'Colonia Escalón, San Salvador', TRUE),
('Grupo Roble', 'Ing. Ricardo Fuentes', 'empleos@roble.com', '2212-0004', 'Metrocentro, San Salvador', TRUE),
('Applaudo Studios', 'Lic. Fernando Gomez', 'hr@applaudostudios.com', '2212-0005', 'World Trade Center, San Salvador', TRUE),
('Avianca El Salvador', 'Ing. Patricia Ruiz', 'reclutamiento@avianca.com', '2212-0006', 'Aeropuerto Internacional Monseñor Romero', TRUE),
('Super Selectos', 'Licda. Carmen Bonilla', 'talenhumano@superselectos.com', '2212-0007', 'Antiguo Cuscatlán, La Libertad', TRUE),
('Claro El Salvador', 'Ing. Mario Henríquez', 'rrhh@claro.com.sv', '2212-0008', 'Paseo General Escalón, San Salvador', TRUE),
('Industrias La Constancia', 'Lic. David Rivas', 'seleccion@ilc.com.sv', '2212-0009', 'Final Paseo 
st 59, San Salvador', TRUE),
('Sykes El Salvador', 'Licda. Elena Turcios', 'jobs@sykes.com', '2212-0010', 'Zona Rosa, San Salvador', TRUE),
('Telus International', 'Ing. Victor Zepeda', 'carreras@telusinternational.com', '2212-0011', 'Santa Tecla, La Libertad', TRUE),
('Global Services CA', 'Lic. Samuel Rivera', 'info@globalservices.com', '2212-0012', 'San Benito, San Salvador', TRUE),
('Freelan Software', 'Ingda. Rosa Lindo', 'admin@freelansoftware.com', '2212-0013', 'Merliot, La Libertad', TRUE),
('Bancolombia Tech', 'Lic. Ernesto Castillo', 'tech@bancolombia.com', '2212-0014', 'Multiplaza, San Salvador', TRUE),
('Innovative Solutions', 'Ing. Javier Medina', 'contacto@innovative.com', '2212-0015', 'Colonia Médica, San Salvador', TRUE),
('Data Systems Corp', 'Licda. Ana Pineda', 'rrhh@datasystems.com', '2212-0016', 'San Salvador', TRUE),
('Alpha Software House', 'Ing. Luis Osorio', 'hola@alphasoft.com', '2212-0017', 'Antiguo Cuscatlán', TRUE),
('Beta Engineering', 'Lic. Oscar Campos', 'contacto@betaeng.com', '2212-0018', 'Santa Tecla', TRUE),
('Gamma Logistics', 'Ingda. Diana Flores', 'rh@gammalog.com', '2212-0019', 'Zonas Francas, Opico', TRUE),
('Delta Consultores', 'Lic. Roberto Meza', 'info@deltaconsultores.com', '2212-0020', 'San Salvador', TRUE),
-- Empresas inactivas de prueba
('Empresa Inactiva 1', 'Contacto Antiguo', 'contacto1@inactiva.com', '2212-0021', 'San Salvador', FALSE),
('Empresa Inactiva 2', 'Contacto Antiguo', 'contacto2@inactiva.com', '2212-0022', 'Santa Tecla', FALSE),
('Empresa Inactiva 3', 'Contacto Antiguo', 'contacto3@inactiva.com', '2212-0023', 'La Libertad', FALSE),
('Empresa Inactiva 4', 'Contacto Antiguo', 'contacto4@inactiva.com', '2212-0024', 'San Salvador', FALSE),
('Empresa Inactiva 5', 'Contacto Antiguo', 'contacto5@inactiva.com', '2212-0025', 'Soyapango', FALSE);


-- 3. Insertar Prácticas Profesionales vinculadas a estudiantes activos (IDs 1 al 20) y empresas activas (IDs 1 al 20)
INSERT INTO practicas (estudiante_id, empresa_id, tutor, fecha_inicio, fecha_fin, horas_requeridas, estado, ciclo_id, activo) VALUES
(1, 1, 'Ing. Carlos Mendoza', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(2, 2, 'Ing. Marta Sánchez', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(3, 3, 'Licda. Sofia Arévalo', '2026-01-20', '2026-05-20', 480, 'FINALIZADA', 1, TRUE),
(4, 4, 'Ing. Ricardo Fuentes', '2026-02-10', NULL, 500, 'EN_CURSO', 1, TRUE),
(5, 5, 'Lic. Fernando Gomez', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(6, 6, 'Ing. Patricia Ruiz', '2026-01-15', NULL, 480, 'EN_CURSO', 1, TRUE),
(7, 7, 'Licda. Carmen Bonilla', '2026-02-05', NULL, 480, 'CANCELADA', 1, FALSE),
(8, 8, 'Ing. Mario Henríquez', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(9, 9, 'Lic. David Rivas', '2026-02-15', NULL, 480, 'EN_CURSO', 1, TRUE),
(10, 10, 'Licda. Elena Turcios', '2026-01-10', '2026-04-30', 480, 'FINALIZADA', 1, TRUE),
(11, 11, 'Ing. Victor Zepeda', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(12, 12, 'Lic. Samuel Rivera', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(13, 13, 'Ingda. Rosa Lindo', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE),
(14, 14, 'Lic. Ernesto Castillo', '2026-01-15', NULL, 480, 'EN_CURSO', 1, TRUE),
(15, 15, 'Ing. Javier Medina', '2026-02-01', NULL, 480, 'EN_CURSO', 1, TRUE);

-- 4. Insertar Registros de Bitácora de ejemplo para las prácticas activas
INSERT INTO registros (practica_id, fecha, horas, actividad) VALUES
(1, '2026-02-02', 8.0, 'Inducción a la plataforma de desarrollo y configuración de entorno de trabajo.'),
(1, '2026-02-03', 7.5, 'Desarrollo de componentes backend para el módulo de reportes.'),
(2, '2026-02-02', 8.0, 'Análisis de requerimientos de base de datos y diseño de consultas SQL.'),
(3, '2026-01-22', 8.0, 'Revisión de flujos de procesos administrativos y atención de sugerencias.'),
(4, '2026-02-11', 6.0, 'Levantamiento de información en campo y levantamiento de planos iniciales.');