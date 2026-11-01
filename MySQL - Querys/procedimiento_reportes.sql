-- Procedimientos Almacenados para los Reportes

USE practicas_db;



-- Reporte 1: General de Prácticas: Filtra opcionalmente por estado o tipo de carrera

DROP PROCEDURE IF EXISTS sp_reporte_general_practicas;

DELIMITER //

CREATE PROCEDURE sp_reporte_general_practicas(
    IN p_estado VARCHAR(20),       
    IN p_tipo_carrera VARCHAR(20)
)
BEGIN
    SELECT 
        p.id AS practica_id,
        e.carnet,
        e.nombre AS estudiante,
        e.tipo_carrera,
        e.carrera,
        em.nombre AS empresa,
        p.tutor,
        p.fecha_inicio,
        p.fecha_fin,
        p.horas_requeridas,
        COALESCE(SUM(r.horas), 0) AS horas_hechas,
        GREATEST(0, p.horas_requeridas - COALESCE(SUM(r.horas), 0)) AS horas_faltantes,
        ROUND((COALESCE(SUM(r.horas), 0) / p.horas_requeridas) * 100, 2) AS porcentaje_avance,
        p.estado
    FROM practicas p
    JOIN estudiantes e ON p.estudiante_id = e.id
    JOIN empresas em ON p.empresa_id = em.id
    LEFT JOIN registros r ON p.id = r.practica_id
    WHERE p.activo = 1
      AND (p_estado = '' OR p.estado = p_estado)
      AND (p_tipo_carrera = '' OR e.tipo_carrera = p_tipo_carrera)
    GROUP BY p.id
    ORDER BY p.id DESC;
END //

DELIMITER ;



-- Reporte 2: Específico de Avance de un Estudiante/Práctica

DROP PROCEDURE IF EXISTS sp_reporte_avance_practica;

DELIMITER //

CREATE PROCEDURE sp_reporte_avance_practica(
    IN p_practica_id INT
)
BEGIN
    SELECT 
        p.id AS practica_id,
        e.carnet,
        e.nombre AS estudiante,
        e.tipo_carrera,
        e.correo AS correo_estudiante,
        e.telefono AS telefono_estudiante,
        em.nombre AS empresa,
        em.contacto AS contacto_empresa,
        em.telefono AS telefono_empresa,
        p.tutor,
        p.fecha_inicio,
        p.fecha_fin,
        p.horas_requeridas,
        COALESCE(SUM(r.horas), 0) AS horas_hechas,
        GREATEST(0, p.horas_requeridas - COALESCE(SUM(r.horas), 0)) AS horas_faltantes,
        ROUND((COALESCE(SUM(r.horas), 0) / p.horas_requeridas) * 100, 2) AS porcentaje_avance,
        p.estado
    FROM practicas p
    JOIN estudiantes e ON p.estudiante_id = e.id
    JOIN empresas em ON p.empresa_id = em.id
    LEFT JOIN registros r ON p.id = r.practica_id
    WHERE p.id = p_practica_id
    GROUP BY p.id;
END //

DELIMITER ;



-- Reporte 3: Específico por Empresa. Listado de pasantes activos en una empresa

DROP PROCEDURE IF EXISTS sp_reporte_practicas_por_empresa;

DELIMITER //

CREATE PROCEDURE sp_reporte_practicas_por_empresa(
    IN p_empresa_id INT
)
BEGIN
    SELECT 
        p.id AS practica_id,
        e.carnet,
        e.nombre AS estudiante,
        e.tipo_carrera,
        p.tutor,
        p.fecha_inicio,
        p.horas_requeridas,
        COALESCE(SUM(r.horas), 0) AS horas_hechas,
        p.estado
    FROM practicas p
    JOIN estudiantes e ON p.estudiante_id = e.id
    LEFT JOIN registros r ON p.id = r.practica_id
    WHERE p.empresa_id = p_empresa_id AND p.activo = 1
    GROUP BY p.id
    ORDER BY e.nombre;
END //

DELIMITER ;



-- Reporte 4: Detalle de Bitácora como Historial de horas de una práctica
DROP PROCEDURE IF EXISTS sp_reporte_bitacora_detallada;

DELIMITER //

CREATE PROCEDURE sp_reporte_bitacora_detallada(
    IN p_practica_id INT
)
BEGIN
    SELECT 
        r.id AS registro_id,
        r.fecha,
        r.horas,
        r.actividad
    FROM registros r
    WHERE r.practica_id = p_practica_id
    ORDER BY r.fecha DESC, r.id DESC;
END //

DELIMITER ;
