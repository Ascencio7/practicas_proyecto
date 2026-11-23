-- Procedimientos Almacenados

USE practicas_db;

-- Migración para bases existentes
SET @sql_tipo_carrera = (
    SELECT IF(
        EXISTS (
            SELECT 1
            FROM information_schema.columns
            WHERE table_schema = 'practicas_db'
              AND table_name = 'estudiantes'
              AND column_name = 'tipo_carrera'
        ),
        'ALTER TABLE estudiantes MODIFY COLUMN tipo_carrera VARCHAR(20) NOT NULL DEFAULT ''TECNICO''',
        'ALTER TABLE estudiantes ADD COLUMN tipo_carrera VARCHAR(20) NOT NULL DEFAULT ''TECNICO'' AFTER carrera'
    )
);
PREPARE stmt_tipo_carrera FROM @sql_tipo_carrera;
EXECUTE stmt_tipo_carrera;
DEALLOCATE PREPARE stmt_tipo_carrera;


-- Procedimiento 1: Registrar las horas

DROP PROCEDURE IF EXISTS sp_registrar_horas;

DELIMITER //

CREATE PROCEDURE sp_registrar_horas(
    IN p_practica_id INT,
    IN p_fecha DATE,
    IN p_horas DECIMAL(4,1),
    IN p_actividad VARCHAR(500)
)
BEGIN
    DECLARE v_total_horas DECIMAL(6,1);
    DECLARE v_horas_requeridas INT;
    DECLARE v_estado VARCHAR(20);

    -- Verificar el estado actual de la práctica
    SELECT estado, horas_requeridas INTO v_estado, v_horas_requeridas
    FROM practicas WHERE id = p_practica_id;

    IF v_estado = 'EN_CURSO' THEN
        -- Insertar el registro en la bitácora
        INSERT INTO registros (practica_id, fecha, horas, actividad) 
        VALUES (p_practica_id, p_fecha, p_horas, p_actividad);

        -- Calcular el total de horas acumuladas
        SELECT COALESCE(SUM(horas), 0) INTO v_total_horas
        FROM registros WHERE practica_id = p_practica_id;

        -- Si alcanza o supera las horas requeridas finalizar automáticamente
        IF v_total_horas >= v_horas_requeridas THEN
            UPDATE practicas 
            SET estado = 'FINALIZADA', fecha_fin = IFNULL(fecha_fin, CURDATE())
            WHERE id = p_practica_id;
        END IF;

        SELECT 'Horas registradas exitosamente' AS mensaje, v_total_horas AS horas_acumuladas;
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No se pueden registrar horas en una práctica que no está en curso.';
    END IF;
END //

DELIMITER ;

-- Procedimiento 15: Registrar estudiante

DROP PROCEDURE IF EXISTS sp_registrar_estudiante;

DELIMITER //

CREATE PROCEDURE sp_registrar_estudiante(
    IN p_carnet VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_carrera VARCHAR(100),
    IN p_tipo_carrera VARCHAR(20),
    IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20)
)
BEGIN
    IF p_tipo_carrera NOT IN ('TECNICO', 'INGENIERIA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nivel de carrera debe ser TECNICO o INGENIERIA.';
    END IF;

    INSERT INTO estudiantes (carnet, nombre, carrera, tipo_carrera, correo, telefono, activo)
    VALUES (p_carnet, p_nombre, p_carrera, p_tipo_carrera, p_correo, p_telefono, TRUE);
END //

DELIMITER ;



-- Procedimiento 16: Actualizar estudiante

DROP PROCEDURE IF EXISTS sp_actualizar_estudiante;

DELIMITER //

CREATE PROCEDURE sp_actualizar_estudiante(
    IN p_id INT,
    IN p_carnet VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_carrera VARCHAR(100),
    IN p_tipo_carrera VARCHAR(20),
    IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20)
)
BEGIN
    IF p_tipo_carrera NOT IN ('TECNICO', 'INGENIERIA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nivel de carrera debe ser TECNICO o INGENIERIA.';
    END IF;

    UPDATE estudiantes
    SET carnet = p_carnet,
        nombre = p_nombre,
        carrera = p_carrera,
        tipo_carrera = p_tipo_carrera,
        correo = p_correo,
        telefono = p_telefono
    WHERE id = p_id;
END //

DELIMITER ;


-- Procedimiento 2: Iniciar la practica

DROP PROCEDURE IF EXISTS sp_iniciar_practica;

DELIMITER //

CREATE PROCEDURE sp_iniciar_practica(
    IN p_estudiante_id INT,
    IN p_empresa_id INT,
    IN p_tutor VARCHAR(100),
    IN p_fecha_inicio DATE,
    IN p_horas_requeridas INT
)
BEGIN
    DECLARE v_activas INT;

    -- Verificar si el estudiante ya tiene una práctica en curso
    SELECT COUNT(*) INTO v_activas
    FROM practicas
    WHERE estudiante_id = p_estudiante_id AND estado = 'EN_CURSO';

    IF v_activas > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'El estudiante ya cuenta con una práctica en curso.';
    ELSE
        INSERT INTO practicas (estudiante_id, empresa_id, tutor, fecha_inicio, horas_requeridas, estado)
        VALUES (p_estudiante_id, p_empresa_id, p_tutor, p_fecha_inicio, p_horas_requeridas, 'EN_CURSO');
        
        SELECT 'Práctica iniciada correctamente' AS mensaje, LAST_INSERT_ID() AS practica_id;
    END IF;
END //

DELIMITER ;



-- Procedimiento 3: Consultar el progreso de las practicas

DROP PROCEDURE IF EXISTS sp_consultar_progreso_practica;

DELIMITER //

CREATE PROCEDURE sp_consultar_progreso_practica(
    IN p_practica_id INT
)
BEGIN
    SELECT 
        p.id AS practica_id,
        e.carnet,
        e.nombre AS estudiante,
        em.nombre AS empresa,
        p.horas_requeridas,
        COALESCE(SUM(r.horas), 0) AS horas_acumuladas,
        (p.horas_requeridas - COALESCE(SUM(r.horas), 0)) AS horas_faltantes,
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



-- Procedimiento 4: Finalizar las practicas

DROP PROCEDURE IF EXISTS sp_finalizar_practica;

DELIMITER //

CREATE PROCEDURE sp_finalizar_practica(
    IN p_practica_id INT,
    IN p_nuevo_estado ENUM('FINALIZADA','CANCELADA'),
    IN p_fecha_fin DATE
)
BEGIN
    UPDATE practicas
    SET estado = p_nuevo_estado,
        fecha_fin = p_fecha_fin
    WHERE id = p_practica_id AND estado = 'EN_CURSO';

    IF ROW_COUNT() > 0 THEN
        SELECT CONCAT('Práctica actualizada a estado: ', p_nuevo_estado) AS mensaje;
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'La práctica no existe o ya se encontraba finalizada/cancelada.';
    END IF;
END //

DELIMITER ;



-- Procedimiento 5: Autenticar usuario

DROP PROCEDURE IF EXISTS sp_autenticar_usuario;

DELIMITER //

CREATE PROCEDURE sp_autenticar_usuario(
    IN p_usuario VARCHAR(40),
    IN p_clave VARCHAR(100)
)
BEGIN
    SELECT id, usuario, nombre
    FROM usuarios
    WHERE usuario = p_usuario 
      AND clave = SHA2(p_clave, 256);
END //

DELIMITER ;



-- Procedimiento 6: Registrar la evaluacion

DROP PROCEDURE IF EXISTS sp_registrar_evaluacion;

DELIMITER //

CREATE PROCEDURE sp_registrar_evaluacion(
    IN p_practica_id INT,
    IN p_tipo_evaluacion ENUM('PARCIAL', 'FINAL'),
    IN p_nota DECIMAL(4,2),
    IN p_comentarios TEXT
)
BEGIN
    DECLARE v_estado VARCHAR(20);

    -- Verificar que la práctica exista y esté en curso
    SELECT estado INTO v_estado
    FROM practicas WHERE id = p_practica_id;

    IF v_estado = 'EN_CURSO' OR v_estado = 'FINALIZADA' THEN
        -- Insertar la evaluación
        INSERT INTO evaluaciones (practica_id, tipo_evaluacion, nota, comentarios) 
        VALUES (p_practica_id, p_tipo_evaluacion, p_nota, p_comentarios);

        SELECT 'Evaluación registrada exitosamente' AS mensaje, LAST_INSERT_ID() AS evaluacion_id;
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No se puede evaluar una práctica cancelada.';
    END IF;
END //

DELIMITER ;



-- Procedimiento 7: Registrar los documentos

DROP PROCEDURE IF EXISTS sp_registrar_documento;

DELIMITER //

CREATE PROCEDURE sp_registrar_documento(
    IN p_practica_id INT,
    IN p_tipo_documento ENUM('CARTA_ENTENDIMIENTO', 'POLIZA_SEGURO', 'INFORME_AVANCE', 'INFORME_FINAL', 'CARTA_APROBACION'),
    IN p_nombre_archivo VARCHAR(255),
    IN p_ruta_archivo VARCHAR(500),
    IN p_observaciones VARCHAR(300)
)
BEGIN
    DECLARE v_existe INT;

    -- Verificar si la práctica existe
    SELECT COUNT(*) INTO v_existe
    FROM practicas WHERE id = p_practica_id;

    IF v_existe > 0 THEN
        -- Insertar el documento con estado predeterminado 'PENDIENTE'
        INSERT INTO documentos (practica_id, tipo_documento, nombre_archivo, ruta_archivo, estado, observaciones) 
        VALUES (p_practica_id, p_tipo_documento, p_nombre_archivo, p_ruta_archivo, 'PENDIENTE', p_observaciones);

        SELECT 'Documento registrado exitosamente' AS mensaje, LAST_INSERT_ID() AS documento_id;
    ELSE
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'La práctica especificada no existe.';
    END IF;
END //

DELIMITER ;



-- Procedimiento 8: Listar las empresas

DROP PROCEDURE IF EXISTS sp_listar_empresas

DELIMITER //

CREATE PROCEDURE sp_listar_empresas()
BEGIN
    SELECT id, nombre, contacto, correo, telefono, direccion 
    FROM empresas 
    ORDER BY nombre;
END //

DELIMITER ;



-- Procedimiento 9: Eliminar estudiante manera logica

DROP PROCEDURE IF EXISTS sp_eliminar_estudiante;

DELIMITER //
CREATE PROCEDURE sp_eliminar_estudiante(IN p_id INT)
BEGIN
    UPDATE estudiantes 
    SET activo = FALSE 
    WHERE id = p_id;
END //
DELIMITER ;


-- Procedimiento 10: Eliminar a las empresas de manera lógica

DROP PROCEDURE IF EXISTS sp_eliminar_empresa;

DELIMITER //

CREATE PROCEDURE sp_eliminar_empresa(IN p_id INT)
BEGIN
	IF EXISTS (SELECT 1 FROM empresas WHERE id = p_id) THEN
	   UPDATE empresas
	   SET activo = FALSE
	   WHERE id = p_id;

	   SELECT 'Éxito' AS resultado, 'Empresa desactivada correctamente.' AS mensaje;
	ELSE
	   	SELECT 'Error' AS resultado, 'La empresa no existe en la base.' AS mensaje;
	END IF;
END //

DELIMITER ;



-- Procedimiento 11: Eliminar las practicas de manera logica

DROP PROCEDURE IF EXISTS sp_eliminar_empresa;

DELIMITER //

CREATE PROCEDURE sp_eliminar_empresa(IN p_id INT)
BEGIN
    UPDATE empresas 
    SET activo = FALSE 
    WHERE id = p_id;
END //

DELIMITER ;



-- Procedimiento 12: Restaurar las Practicas

DROP PROCEDURE IF EXISTS sp_restaurar_practica;

DELIMITER //

CREATE PROCEDURE sp_restaurar_practica(IN p_id INT)
BEGIN
	IF EXISTS (SELECT 1 FROM practicas WHERE id = p_id) THEN
	   UPDATE practicas
	   SET activo = TRUE,
	   	   estado = 'EN_CURSO'
	   WHERE id = p_id;

	   SELECT 'Éxito' AS resultado, 'La práctica ha sido restaurada correctamente.' AS mensaje;
	ELSE
		SELECT 'Error' AS resultado, 'La práctica no existe en la base.' AS mensaje;
	END IF;
END //

DELIMITER ;



-- Procedimiento 13: Restaurar los Estudiantes

DROP PROCEDURE IF EXISTS sp_restaurar_estudiante;

DELIMITER //
CREATE PROCEDURE sp_restaurar_estudiante(IN p_id INT)
BEGIN
    UPDATE estudiantes 
    SET activo = TRUE 
    WHERE id = p_id;
END //

DELIMITER ;



-- Procedimiento 14: Restaurar a las Empresas

DROP PROCEDURE IF EXISTS sp_restaurar_empresa;

DELIMITER //

CREATE PROCEDURE sp_restaurar_empresa(IN p_id INT)
BEGIN
    UPDATE empresas 
    SET activo = TRUE 
    WHERE id = p_id;
END //

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_registrar_estudiante;

DELIMITER //
CREATE PROCEDURE sp_registrar_estudiante(
    IN p_carnet VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_carrera VARCHAR(100),
    IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20)
)
BEGIN
    INSERT INTO estudiantes (carnet, nombre, carrera, correo, telefono, activo) 
    VALUES (p_carnet, p_nombre, p_carrera, p_correo, p_telefono, TRUE);
END //
DELIMITER ;

-- Procedimiento para Registrar Estudiante
DROP PROCEDURE IF EXISTS sp_registrar_estudiante;

DELIMITER //
CREATE PROCEDURE sp_registrar_estudiante(
    IN p_carnet VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_carrera VARCHAR(100),
    IN p_tipo_carrera VARCHAR(20),
    IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20)
)
BEGIN
    IF p_tipo_carrera NOT IN ('TECNICO', 'INGENIERIA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nivel de carrera debe ser TECNICO o INGENIERIA.';
    END IF;

    INSERT INTO estudiantes (carnet, nombre, carrera, tipo_carrera, correo, telefono, activo) 
    VALUES (p_carnet, p_nombre, p_carrera, p_tipo_carrera, p_correo, p_telefono, TRUE);
END //
DELIMITER ;


-- Procedimiento para Actualizar Estudiante
DROP PROCEDURE IF EXISTS sp_actualizar_estudiante;

DELIMITER //
CREATE PROCEDURE sp_actualizar_estudiante(
    IN p_id INT,
    IN p_carnet VARCHAR(20),
    IN p_nombre VARCHAR(100),
    IN p_carrera VARCHAR(100),
    IN p_tipo_carrera VARCHAR(20),
    IN p_correo VARCHAR(100),
    IN p_telefono VARCHAR(20)
)
BEGIN
    IF p_tipo_carrera NOT IN ('TECNICO', 'INGENIERIA') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El nivel de carrera debe ser TECNICO o INGENIERIA.';
    END IF;

    UPDATE estudiantes 
    SET carnet = p_carnet, 
        nombre = p_nombre, 
        carrera = p_carrera,
        tipo_carrera = p_tipo_carrera, 
        correo = p_correo, 
        telefono = p_telefono 
    WHERE id = p_id;
END //
DELIMITER ;