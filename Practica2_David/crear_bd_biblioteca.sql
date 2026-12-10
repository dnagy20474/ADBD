-- ==========================================================
-- PROYECTO: BASE DE DATOS DE UNA BIBLIOTECA
-- ARCHIVO: crear_base_datos_biblioteca.sql
-- DESCRIPCIÓN:
-- Este archivo crea desde cero la base de datos de la biblioteca
-- y todas las tablas necesarias para gestionar autores, libros,
-- usuarios, préstamos, detalles de préstamos y movimientos
-- históricos.
--
-- IMPORTANTE:
-- La instrucción DROP DATABASE elimina la base de datos biblioteca
-- si ya existe, junto con todas sus tablas y sus datos.
-- Ejecuta este archivo solamente si quieres crear la base de datos
-- desde cero.
--
-- Requisitos recomendados: MySQL 8.0.16 o superior.
-- ==========================================================

-- Si existe una base de datos anterior con este nombre, se elimina.
DROP DATABASE IF EXISTS biblioteca;

-- Creamos la base de datos.
CREATE DATABASE biblioteca
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_spanish_ci;

-- Indicamos que trabajaremos dentro de la base de datos biblioteca.
USE biblioteca;


-- ==========================================================
-- 1. TABLA AUTORES
-- ==========================================================
-- Esta tabla almacena los datos de los autores de los libros.
-- Cada autor tiene un identificador único.
-- El nombre es obligatorio y, si no se indica la nacionalidad,
-- se guardará el valor "Desconocida".

CREATE TABLE autores (
    -- Identificador único del autor.
    -- AUTO_INCREMENT genera el identificador automáticamente.
    -- PRIMARY KEY establece la clave primaria de la tabla.
            id_autor INT AUTO_INCREMENT PRIMARY KEY,

    -- Nombre del autor. No puede dejarse vacio ni ser NULL.
            nombre VARCHAR(100) NOT NULL,

    -- Nacionalidad del autor.
    -- Si no se indica, se asigna "Desconocida" por defecto.
            nacionalidad VARCHAR(50) NOT NULL DEFAULT 'Desconocida'

) ENGINE = InnoDB;


-- ==========================================================
-- 2. TABLA LIBROS
-- ==========================================================
-- Esta tabla contiene los libros disponibles en la biblioteca.
-- Cada libro esta relacionado con un autor mediante id_autor.
-- El ISBN es obligatorio y no puede repetirse.

CREATE TABLE libros (
    -- Identificador único del libro.
            id_libro INT AUTO_INCREMENT PRIMARY KEY,

    -- Título del libro. Es un dato obligatorio.
            titulo VARCHAR(150) NOT NULL,

    -- Código ISBN del libro.
    -- NOT NULL obliga a introducirlo y UNIQUE evita duplicados.
            isbn VARCHAR(20) NOT NULL UNIQUE,

    -- Año en el que se publicó el libro.
    -- El CHECK impide introducir años iguales o inferiores a cero.
    -- El control del año futuro se realiza mediante triggers,
    -- porque MySQL no permite usar CURRENT_DATE en una restricción CHECK.
            anio_publicacion INT NOT NULL,
            CONSTRAINT chk_anio_publicacion_positivo
                CHECK (anio_publicacion > 0),

    -- Identificador del autor al que pertenece el libro.
    -- Es obligatorio y funciona como clave foranea.
            id_autor INT NOT NULL,

    -- Relaciona cada libro con un autor existente.
            CONSTRAINT fk_libros_autores
                FOREIGN KEY (id_autor)
                    REFERENCES autores(id_autor)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT
) ENGINE = InnoDB;


-- ==========================================================
-- 3. TABLA USUARIOS
-- ==========================================================
-- Esta tabla guarda los datos de las personas que utilizan
-- la biblioteca.
-- El correo electrónico es único y la fecha de registro se
-- establece automáticamente si no se indica otra.

CREATE TABLE usuarios (
    -- Identificador único del usuario.
           id_usuario INT AUTO_INCREMENT PRIMARY KEY,

    -- Nombre completo del usuario. Es obligatorio.
           nombre VARCHAR(100) NOT NULL,

    -- Correo electrónico obligatorio y sin duplicados.
           correo VARCHAR(100) NOT NULL UNIQUE,

    -- Fecha en la que se registra el usuario.
    -- Si no se indica, se utiliza la fecha actual.
           fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),

    -- Fecha de nacimiento. Es obligatoria.
    -- La mayoría de edad se comprueba mediante triggers.
           fecha_nacimiento DATE NOT NULL
) ENGINE = InnoDB;


-- ==========================================================
-- 4. TABLA PRÉSTAMOS
-- ==========================================================
-- Esta tabla almacena la información general de cada préstamo.
-- Cada préstamo pertenece obligatoriamente a un usuario.
-- Un préstamo puede incluir uno o varios libros, que se guardan
-- en la tabla detalles_prestamo.

CREATE TABLE prestamos (
    -- Identificador único del prestamo.
           id_prestamo INT AUTO_INCREMENT PRIMARY KEY,

    -- Fecha en la que se realiza el préstamo.
    -- Si no se indica, se utiliza la fecha actual.
           fecha_prestamo DATE NOT NULL DEFAULT (CURRENT_DATE),

    -- Estado del préstamo.
    -- Solo se permiten los valores indicados.
    -- Los préstamos nuevos comienzan como "Activo".
           estado ENUM('Activo', 'Devuelto', 'Retrasado')
                   NOT NULL DEFAULT 'Activo',

    -- Usuario que realiza el préstamo.
    -- Es obligatorio y debe existir en la tabla usuarios.
           id_usuario INT NOT NULL,

    -- Relacion entre el prestamo y el usuario.
           CONSTRAINT fk_prestamos_usuarios
               FOREIGN KEY (id_usuario)
                   REFERENCES usuarios(id_usuario)
                   ON UPDATE CASCADE
                   ON DELETE RESTRICT
) ENGINE = InnoDB;


-- ==========================================================
-- 5. TABLA DETALLES_PRESTAMO
-- ==========================================================
-- Esta tabla indica que libros forman parte de cada préstamo.
-- Cada registro relaciona un préstamo con un libro concreto.
-- También guarda la fecha prevista y la fecha real de devolución.
-- La fecha real puede ser NULL mientras el libro no se haya devuelto.

CREATE TABLE detalles_prestamo (
    -- Identificador único del detalle.
           id_detalle INT AUTO_INCREMENT PRIMARY KEY,

    -- Préstamo al que pertenece este detalle.
           id_prestamo INT NOT NULL,

    -- Libro incluido en el prestamo.
           id_libro INT NOT NULL,

    -- Fecha límite para devolver el libro.
           fecha_devolucion_prevista DATE NOT NULL,

    -- Fecha en la que se devuelve realmente el libro.
    -- Puede quedar vacía (NULL) hasta que se registre la devolución.
           fecha_devolucion_real DATE NULL,

    -- Relacion con la tabla préstamos.
           CONSTRAINT fk_detalles_prestamos
               FOREIGN KEY (id_prestamo)
                   REFERENCES prestamos(id_prestamo)
                   ON UPDATE CASCADE
                   ON DELETE RESTRICT,

    -- Relacion con la tabla libros.
           CONSTRAINT fk_detalles_libros
               FOREIGN KEY (id_libro)
                   REFERENCES libros(id_libro)
                   ON UPDATE CASCADE
                   ON DELETE RESTRICT
) ENGINE = InnoDB;


-- ==========================================================
-- 6. TABLA MOVIMIENTOS_HISTORICOS
-- ==========================================================
-- Esta tabla guarda un historial de los movimientos realizados
-- con los libros, como los prestamos y las devoluciones.
-- La fecha y la hora se rellenan automáticamente.
-- Los triggers del segundo archivo impediran modificar o borrar
-- movimientos históricos una vez guardados.

CREATE TABLE movimientos_historicos (
    -- Identificador único del movimiento historico.
                                        id_movimiento INT AUTO_INCREMENT PRIMARY KEY,

    -- Libro al que corresponde el movimiento.
                                        id_libro INT NOT NULL,

    -- Tipo de movimiento permitido.
                                        tipo_movimiento ENUM('PRESTAMO', 'DEVOLUCION') NOT NULL,

    -- Fecha y hora en la que se registra el movimiento.
    -- CURRENT_TIMESTAMP asigna automáticamente el momento actual.
                                        fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Relacion con el libro correspondiente.
             CONSTRAINT fk_movimientos_libros
                FOREIGN KEY (id_libro)
                    REFERENCES libros(id_libro)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT
) ENGINE = InnoDB;


-- ==========================================================
-- FIN DEL ARCHIVO DE CREACIÓN DE LA BASE DE DATOS
-- ==========================================================
-- Una vez ejecutado este archivo, ejecuta el archivo
-- crear_triggers_biblioteca.sql para crear las comprobaciones
-- automáticas y el registro de movimientos históricos.