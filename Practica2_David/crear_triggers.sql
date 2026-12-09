
-- ==========================================================
-- TRIGGER 1: COMPROBAR EDAD DEL USUARIO
-- ==========================================================

-- DELIMITER $$ cambia temporalmente el delimitador.
-- Lo hacemos porque el trigger contiene varias instrucciones
-- que terminan en punto y coma (;).
-- De esta manera, MySQL sabe que el trigger termina en $$.

DELIMITER $$

-- CREATE TRIGGER crea un nuevo trigger llamado comprovar_edat.
-- BEFORE INSERT indica que se ejecutara antes de insertar
-- un nuevo registro en la tabla usuaris.
-- FOR EACH ROW significa que se comprobara cada usuario
-- que se intente insertar.

CREATE TRIGGER comprovar_edat
    BEFORE INSERT ON usuaris
    FOR EACH ROW

BEGIN

    -- IF permite comprobar una condicion.
    -- NEW hace referencia a los datos que queremos insertar.
    -- DATE_SUB resta 18 años a la fecha actual.
    -- CURDATE() obtiene la fecha actual del sistema.
    -- Si la fecha de nacimiento es posterior a esa fecha,
    -- significa que el usuario todavía no tiene 18 años.

    IF NEW.data_naixement > DATE_SUB(CURDATE(), INTERVAL 18 YEAR) THEN

        -- SIGNAL SQLSTATE '45000' genera un error personalizado.
        -- De esta forma, se cancela la inserción del usuario.
        -- MESSAGE_TEXT muestra el mensaje de error.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'L usuari ha de ser major de 18 anys';

    END IF;

-- END indica el final del bloque de instrucciones.
END$$

-- Volvemos a establecer el delimitador normal (;).

DELIMITER ;


-- ==========================================================
-- TRIGGER 2: COMPROBAMOS EDAD AL MODIFICAR UN USUARIO
-- ==========================================================

-- Cambiamos el delimitador para poder crear el trigger.

DELIMITER $$

-- Este trigger se ejecuta antes de actualizar un usuario.
-- BEFORE UPDATE indica que se ejecuta antes de modificar
-- cualquier registro de la tabla usuaris.
-- NEW contiene los nuevos datos que queremos guardar.

CREATE TRIGGER comprovar_edat_update
    BEFORE UPDATE ON usuaris
    FOR EACH ROW

BEGIN

    -- Comprobamos si la nueva fecha de nacimiento indica
    -- que el usuario és menor de 18 años.
    -- Se utiliza la misma condición que en el trigger anterior.

    IF NEW.data_naixement > DATE_SUB(CURDATE(), INTERVAL 18 YEAR) THEN

        -- Si no cumple la condicion, MySQL muestra un error
        -- y no permite realizar la modificacion.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'L usuari ha de ser major de 18 anys';

    END IF;

END$$

-- Recuperamos el delimitador normal.

DELIMITER ;


-- ==========================================================
-- TRIGGER 3: COMPROBAR AÑO DE PUBLICACIÓN
-- ==========================================================

DELIMITER $$

-- Creamos un trigger que se ejecuta antes de insertar
-- un libro nuevo en la tabla llibres.

CREATE TRIGGER comprovar_any_llibre
    BEFORE INSERT ON llibres
    FOR EACH ROW

BEGIN

    -- YEAR(CURDATE()) obtiene solamente el año actual.
    -- NEW.any_publicacio contiene el año que queremos insertar.
    -- Si el año del libro es superior al actual,
    -- significa que se trata de una fecha futura.

    IF NEW.any_publicacio > YEAR(CURDATE()) THEN

        -- Si el año es futuro, mostramos un error
        -- e impedimos que se guarde el libro.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'L any de publicacio no pot ser futur';

    END IF;

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 4: COMPROBAR AÑO DE PUBLICACIÓN AL ACTUALIZAR
-- ==========================================================

DELIMITER $$

-- Este trigger se ejecuta antes de actualizar
-- un registro de la tabla llibres.

CREATE TRIGGER comprovar_any_llibre_update
    BEFORE UPDATE ON llibres
    FOR EACH ROW

BEGIN

    -- Comprobamos que el nuevo año de publicacion
    -- no sea superior al año actual del sistema.

    IF NEW.any_publicacio > YEAR(CURDATE()) THEN

        -- Si el año es futuro, MySQL genera un error
        -- y no permite guardar la modificacion.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'L any de publicacio no pot ser futur';

    END IF;

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 5: COMPROBAR FECHA DE DEVOLUCIÓN
-- ==========================================================

DELIMITER $$

-- Creamos un trigger que se ejecuta antes de insertar
-- un nuevo detalle en la tabla detalls_prestec.

CREATE TRIGGER comprovar_devolucio
    BEFORE INSERT ON detalls_prestec
    FOR EACH ROW

BEGIN

    -- DECLARE permite crear una variable local.
    -- En este caso, creamos data_p para guardar
    -- la fecha en la que se realizó el préstamo.
    -- DATE indica que la variable almacenara una fecha.

    DECLARE data_p DATE;

    -- SELECT obtiene la fecha del préstamo desde la tabla prestecs.
    -- INTO data_p guarda el resultado dentro de nuestra variable.
    -- NEW.id_prestec identifica el préstamo al que pertenece
    -- el detalle que estamos intentando insertar.

    SELECT data_prestec INTO data_p
    FROM prestecs
    WHERE id_prestec = NEW.id_prestec;

    -- Comprobamos dos condiciones:
    -- 1. Que exista una fecha real de devolución.
    -- 2. Que esa fecha no sea anterior a la fecha del préstamo.
    --
    -- IS NOT NULL comprueba que el campo tenga una fecha.
    -- Si el campo está vacío, significa que todavía no se ha devuelto.

    IF NEW.data_devolucio_real IS NOT NULL
        AND NEW.data_devolucio_real < data_p THEN

        -- Si la fecha de devolución es incorrecta,
        -- MySQL muestra un error y cancela la insercion.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La devolucio no pot ser anterior al prestec';

    END IF;

END$$

DELIMITER ;


-- ==========================================================
-- TRIGGER 6: COMPROBAR FECHA DE DEVOLUCIÓN AL ACTUALIZAR
-- ==========================================================

DELIMITER $$

-- Se ejecuta antes de modificar un registro
-- de la tabla detalls_prestec.

CREATE TRIGGER comprovar_devolucio_update
    BEFORE UPDATE ON detalls_prestec
    FOR EACH ROW

BEGIN

    -- Creamos una variable para guardar la fecha
    -- en la que se realizó el préstamo.

    DECLARE data_p DATE;

    -- Consultamos la fecha del préstamo correspondiente
    -- al detalle que estamos modificando.

    SELECT data_prestec INTO data_p
    FROM prestecs
    WHERE id_prestec = NEW.id_prestec;

    -- Comprobamos que la nueva fecha de devolución
    -- no sea anterior a la fecha del préstamo.

    IF NEW.data_devolucio_real IS NOT NULL
        AND NEW.data_devolucio_real < data_p THEN

        -- Si la fecha no és correcta, se genera un error
        -- y no se permite realizar la modificación.

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La devolució no pot ser anterior al préstec';

    END IF;

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 7: REGISTRAR UN PRÉSTAMO EN EL HISTORIC
-- ==========================================================

DELIMITER $$

-- Este trigger se ejecuta después de insertar
-- un nuevo detalle en la tabla detalls_prestec.
-- AFTER INSERT significa que primero se guarda el detalle
-- y después se registra el movimiento en el historico.

CREATE TRIGGER registrar_prestec
    AFTER INSERT ON detalls_prestec
    FOR EACH ROW

BEGIN

    -- Insertamos un nuevo movimiento en la tabla
    -- movimientos_historicos.
    --
    -- Guardamos el ID del libro y el tipo de movimiento.
    -- El valor PRESTAMO indica que el libro acaba de prestarse.
    -- La fecha y hora se rellenan automáticamente gracias
    -- al DEFAULT CURRENT_TIMESTAMP de la tabla historica.

    INSERT INTO movimientos_historicos
    (id_libro, tipo_movimiento)
    VALUES
        (NEW.id_llibre, 'PRESTAMO');

    -- Comprobamos si el detalle ya tiene una fecha real
    -- de devolución en el momento de su inserción.
    -- Esto puede ocurrir si se introduce un préstamo
    -- que ya tiene registrada su devolución.

    IF NEW.data_devolucio_real IS NOT NULL THEN

        -- Si ya existe una fecha real de devolución,
        -- también guardamos un movimiento de DEVOLUCION
        -- en la tabla movimientos_historicos.

        INSERT INTO movimientos_historicos
        (id_libro, tipo_movimiento)
        VALUES
            (NEW.id_llibre, 'DEVOLUCION');

    END IF;

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 8: REGISTRAR UNA DEVOLUCIÓN EN EL HISTORIC
-- ==========================================================

DELIMITER $$

-- Este trigger se ejecuta después de actualizar
-- un registro de la tabla detalls_prestec.

CREATE TRIGGER registrar_devolucio
    AFTER UPDATE ON detalls_prestec
    FOR EACH ROW

BEGIN

    -- OLD hace referencia a los datos que tenía el registro
    -- antes de realizar la modificación.
    --
    -- NEW hace referencia a los datos nuevos después
    -- de realizar la modificación.
    --
    -- Comprobamos que antes no hubiera una fecha de devolución
    -- y que después de la modificación ya exista una.
    --
    -- De esta manera evitamos registrar varias devoluciones
    -- si modificamos otros campos del mismo detalle.

    IF OLD.data_devolucio_real IS NULL
        AND NEW.data_devolucio_real IS NOT NULL THEN

        -- Insertamos el movimiento de devolución
        -- en la tabla de movimientos históricos.
        -- Guardamos el identificador del libro y el tipo
        -- de movimiento correspondiente.

        INSERT INTO movimientos_historicos
        (id_libro, tipo_movimiento)
        VALUES
            (NEW.id_llibre, 'DEVOLUCION');

    END IF;

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 9: PROTEGER EL HISTORIC CONTRA UPDATE
-- ==========================================================

DELIMITER $$

-- Creamos un trigger que se ejecuta antes de modificar
-- cualquier registro de la tabla movimientos_historicos.

CREATE TRIGGER protegir_historic_update
    BEFORE UPDATE ON movimientos_historicos
    FOR EACH ROW

BEGIN

    -- SIGNAL genera un error personalizado.
    -- De esta manera, impedimos que se pueda modificar
    -- cualquier movimiento que ya esté guardado en el histórico.

    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No es pot modificar l historic';

END$$

DELIMITER ;



-- ==========================================================
-- TRIGGER 10: PROTEGER EL HISTORIC CONTRA DELETE
-- ==========================================================

DELIMITER $$

-- Este trigger se ejecuta antes de eliminar
-- cualquier registro de la tabla movimientos_historicos.

CREATE TRIGGER protegir_historic_delete
    BEFORE DELETE ON movimientos_historicos
    FOR EACH ROW

BEGIN

    -- Generamos un error para impedir que se eliminen
    -- los movimientos históricos.
    -- Asi conseguimos conservar los registros guardados.

    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No es pot eliminar l historic';

END$$

DELIMITER ;
