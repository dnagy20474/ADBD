-- ==========================================================
-- PROYECTO: BASE DE DATOS DE UNA BIBLIOTECA
-- ARCHIVO: crear_triggers_biblioteca.sql
-- DESCRIPCIÓN:
-- Este archivo crea los triggers que completan las validaciones
-- de la base de datos y registran automáticamente los movimientos
-- de préstamos y devoluciones.
--
-- IMPORTANTE:
-- Primero debe haberse ejecutado crear_base_datos_biblioteca.sql.
-- Este archivo utiliza los nombres de tablas y columnas definidos
-- en ese archivo.
--
-- Requisitos recomendados: MySQL 8.0.16 o superior.
-- ==========================================================

USE biblioteca;


-- ==========================================================
-- TRIGGER 1: COMPROBAR LA EDAD AL INSERTAR UN USUARIO
-- ==========================================================
-- Comprueba que el usuario tenga al menos 18 años antes de
-- guardar un nuevo registro en la tabla usuarios.

DELIMITER $$

CREATE TRIGGER comprobar_edad_usuario_insert
    BEFORE INSERT ON usuarios
    FOR EACH ROW
BEGIN
    -- DATE_SUB resta 18 años a la fecha actual.
    -- Si la fecha de nacimiento es posterior a ese resultado,
    -- significa que la persona todavía no ha cumplido 18 años.
    IF NEW.fecha_nacimiento > DATE_SUB(CURDATE(), INTERVAL 18 YEAR) THEN

        -- SIGNAL genera un error y cancela la inserción.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El usuario debe tener al menos 18 años';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 2: COMPROBAR LA EDAD AL MODIFICAR UN USUARIO
-- ==========================================================
-- Realiza la misma comprobación que el trigger anterior,
-- pero antes de actualizar los datos de un usuario.
-- Asi se evita que un usuario existente pase a tener una fecha
-- de nacimiento que indique que es menor de edad.

DELIMITER $$

CREATE TRIGGER comprobar_edad_usuario_update
    BEFORE UPDATE ON usuarios
    FOR EACH ROW
BEGIN
    -- NEW contiene los valores que se quieren guardar.
    -- Se comprueba la nueva fecha de nacimiento.
    IF NEW.fecha_nacimiento > DATE_SUB(CURDATE(), INTERVAL 18 YEAR) THEN

        -- Si no cumple la edad minima, se cancela la modificación.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El usuario debe tener al menos 18 años';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 3: COMPROBAR EL AÑO DE PUBLICACIÓN AL INSERTAR
-- ==========================================================
-- Impide insertar libros cuyo año de publicación sea posterior
-- al año actual.

DELIMITER $$

CREATE TRIGGER comprobar_anio_libro_insert
    BEFORE INSERT ON libros
    FOR EACH ROW
BEGIN
    -- YEAR(CURDATE()) obtiene el año actual.
    -- NEW.anio_publicacion contiene el año que se quiere insertar.
    IF NEW.anio_publicacion > YEAR(CURDATE()) THEN

        -- Si el año es futuro, se cancela la inserción.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El año de publicación no puede ser futuro';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 4: COMPROBAR EL AÑO DE PUBLICACIÓN AL ACTUALIZAR
-- ==========================================================
-- Evita que, al modificar un libro, se le asigne un año futuro.

DELIMITER $$

CREATE TRIGGER comprobar_anio_libro_update
    BEFORE UPDATE ON libros
    FOR EACH ROW
BEGIN
    -- Se comprueba el nuevo año de publicacion.
    IF NEW.anio_publicacion > YEAR(CURDATE()) THEN

        -- Si el año es futuro, se cancela la modificación.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El año de publicación no puede ser futuro';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 5: COMPROBAR LA FECHA DE DEVOLUCIÓN AL INSERTAR
-- ==========================================================
-- Comprueba que la fecha real de devolución no sea anterior
-- a la fecha en la que se realizó el préstamo.

DELIMITER $$

CREATE TRIGGER comprobar_fecha_devolucion_insert
    BEFORE INSERT ON detalles_prestamo
    FOR EACH ROW
BEGIN
    -- Variable local para guardar la fecha del prestamo.
    DECLARE fecha_del_prestamo DATE;

    -- Buscamos la fecha del préstamo al que pertenece el detalle.
    -- El resultado se guarda en la variable fecha_del_prestamo.
    SELECT fecha_prestamo
    INTO fecha_del_prestamo
    FROM prestamos
    WHERE id_prestamo = NEW.id_prestamo;

    -- Solo se comprueba la fecha real si se ha indicado.
    -- Si existe, no puede ser anterior a la fecha del préstamo.
    IF NEW.fecha_devolucion_real IS NOT NULL
        AND NEW.fecha_devolucion_real < fecha_del_prestamo THEN

        -- SIGNAL cancela la inserción si la fecha no és correcta.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de devolución no puede ser anterior a la fecha del préstamo';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 6: COMPROBAR LA FECHA DE DEVOLUCIÓN AL ACTUALIZAR
-- ==========================================================
-- Realiza la misma comprobación cuando se modifica un detalle
-- de préstamo, por ejemplo, al registrar la fecha de devolución.

DELIMITER $$

CREATE TRIGGER comprobar_fecha_devolucion_update
    BEFORE UPDATE ON detalles_prestamo
    FOR EACH ROW
BEGIN
    -- Variable local para guardar la fecha del prestamo.
    DECLARE fecha_del_prestamo DATE;

    -- Consultamos la fecha del prestamo asociado al detalle.
    SELECT fecha_prestamo
    INTO fecha_del_prestamo
    FROM prestamos
    WHERE id_prestamo = NEW.id_prestamo;

    -- Si se ha indicado una fecha real de devolución,
    -- comprobamos que no sea anterior al préstamo.
    IF NEW.fecha_devolucion_real IS NOT NULL
        AND NEW.fecha_devolucion_real < fecha_del_prestamo THEN

        -- Si la fecha no es valida, se cancela la modificación.
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha de devolución no puede ser anterior a la fecha del préstamo';

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 7: REGISTRAR UN PRÉSTAMO EN EL HISTÓRICO
-- ==========================================================
-- Se ejecuta después de insertar un detalle de préstamo.
-- Registra el movimiento PRÉSTAMO en la tabla històrica.
-- Si el detalle ya contiene una fecha real de devolución,
-- también registra el movimiento DEVOLUCIÓN.

DELIMITER $$

CREATE TRIGGER registrar_prestamo_historico
    AFTER INSERT ON detalles_prestamo
    FOR EACH ROW
BEGIN
    -- Registramos el préstamo del libro.
    -- La fecha y la hora se generan automáticamente en la tabla.
    INSERT INTO movimientos_historicos
    (id_libro, tipo_movimiento)
    VALUES
        (NEW.id_libro, 'PRESTAMO');

    -- Si el libro ya aparece como devuelto al insertar el detalle,
    -- también guardamos el movimiento de devolución.
    IF NEW.fecha_devolucion_real IS NOT NULL THEN

        INSERT INTO movimientos_historicos
        (id_libro, tipo_movimiento)
        VALUES
            (NEW.id_libro, 'DEVOLUCION');

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 8: REGISTRAR UNA DEVOLUCIÓN EN EL HISTÓRICO
-- ==========================================================
-- Se ejecuta después de actualizar un detalle de préstamo.
-- Registra la devolución solamente cuando antes no había fecha
-- real de devolución y, después de la modificación, ya existe.
-- De esta forma no se registran devoluciones repetidas al
-- modificar otros datos del mismo detalle.

DELIMITER $$

CREATE TRIGGER registrar_devolucion_historico
    AFTER UPDATE ON detalles_prestamo
    FOR EACH ROW
BEGIN
    -- OLD contiene los valores anteriores a la modificación.
    -- NEW contiene los valores nuevos.
    IF OLD.fecha_devolucion_real IS NULL
        AND NEW.fecha_devolucion_real IS NOT NULL THEN

        -- Registramos la devolucion del libro en el historico.
        INSERT INTO movimientos_historicos
        (id_libro, tipo_movimiento)
        VALUES
            (NEW.id_libro, 'DEVOLUCION');

    END IF;
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 9: IMPEDIR MODIFICAR EL HISTÓRICO
-- ==========================================================
-- Evita que se modifiquen movimientos que ya están guardados.
-- El histórico debe conservar los datos originales de cada evento.

DELIMITER $$

CREATE TRIGGER impedir_actualizar_historico
    BEFORE UPDATE ON movimientos_historicos
    FOR EACH ROW
BEGIN
    -- Se genera un error para cancelar cualquier actualización.
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se permite modificar los movimientos históricos';
END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 10: IMPEDIR ELIMINAR REGISTROS DEL HISTÓRICO
-- ==========================================================
-- Evita que se borren movimientos históricos.
-- De esta manera se conserva el registro de préstamos y devoluciones.

DELIMITER $$

CREATE TRIGGER impedir_eliminar_historico
    BEFORE DELETE ON movimientos_historicos
    FOR EACH ROW
BEGIN
    -- Se genera un error para cancelar cualquier eliminación.
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se permite eliminar los movimientos históricos';
END$$

DELIMITER ;


-- ==========================================================
-- FIN DEL ARCHIVO DE TRIGGERS
-- ==========================================================
-- La base de datos ya dispone de las comprobaciones automáticas
-- y del registro de movimientos históricos.
--
-- NOTA:
-- Los triggers impiden UPDATE y DELETE normales sobre el histórico.
-- Para reforzar la protección, también se deben limitar los permisos
-- de los usuarios de la aplicación en MySQL.
