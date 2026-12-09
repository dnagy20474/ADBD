
-- ==========================================================
-- CREACIÓN DE LA BASE DE DATOS
-- ==========================================================

-- CREATE DATABASE sirve para crear una base de datos nueva.
-- En este caso, la base de datos se llamará "biblioteca".
-- Dentro de ella guardaremos todas las tablas del proyecto.

CREATE DATABASE biblioteca;

-- Con USE indicamos a MySQL que queremos trabajar
-- dentro de la base de datos "biblioteca".
-- De esta manera, las tablas que creemos a continuación
-- se guardaran dentro de esta base de datos.

USE biblioteca;

-- ==========================================================
-- 1. TABLA AUTORS
-- ==========================================================

-- Esta tabla guarda la información de los autores
-- de los libros que tiene la biblioteca.

CREATE TABLE autors (

    -- INT indica que el campo almacena números enteros.
    -- AUTO_INCREMENT hace que el identificador aumente
    -- automáticamente cada vez que introducimos un autor.
    -- PRIMARY KEY indica que es la clave primaria de la tabla.
    -- Esto significa que cada autor tendra un ID diferente
    -- y que no puede haber valores repetidos ni nulos.

            id_autor INT AUTO_INCREMENT PRIMARY KEY,

    -- VARCHAR(100) permite guardar texto de hasta 100 caracteres.
    -- NOT NULL indica que este campo es obligatorio.
    -- Por tanto, no podemos introducir un autor sin nombre.

            nom VARCHAR(100) NOT NULL,

    -- VARCHAR(50) permite guardar la nacionalidad del autor
    -- con un máximo de 50 caracteres.
    -- DEFAULT 'Desconeguda' establece un valor por defecto.
    -- Si no indicamos la nacionalidad al insertar un autor,
    -- MySQL guardará automáticamente 'Desconeguda'.

            nacionalitat VARCHAR(50) DEFAULT 'Desconeguda'

);

-- ==========================================================
-- 2. TABLA LLIBRES
-- ==========================================================

-- Esta tabla almacena los libros que forman parte
-- del catálogo de la biblioteca.

CREATE TABLE llibres (

    -- Identificador único de cada libro.
    -- AUTO_INCREMENT genera el ID automáticamente.
    -- PRIMARY KEY establece la clave primaria.

             id_llibre INT AUTO_INCREMENT PRIMARY KEY,

    -- Guarda el título del libro.
    -- VARCHAR(150) permite almacenar hasta 150 caracteres.
    -- NOT NULL obliga a introducir un título.

             titol VARCHAR(150) NOT NULL,

    -- Guarda el ISBN del libro.
    -- VARCHAR(20) permite almacenar hasta 20 caracteres.
    -- NOT NULL obliga a introducir un ISBN.
    -- UNIQUE impide que dos libros tengan el mismo ISBN.
    -- De esta manera, cada libro tiene un ISBN diferente.

                         isbn VARCHAR(20) NOT NULL UNIQUE,

    -- Guarda el año de publicación del libro.
    -- INT permite almacenar un número entero.
    -- NOT NULL obliga a introducir el año de publicación.
    -- Más adelante se puede añadir una restricción
    -- para impedir que se introduzcan años futuros.

                         any_publicacio INT NOT NULL,

    -- Este campo guarda el ID del autor del libro.
    -- NOT NULL indica que todos los libros deben tener autor.
    -- Este campo funciona como clave foránea (FOREIGN KEY).

                         id_autor INT NOT NULL,

    -- FOREIGN KEY establece una relacion entre dos tablas.
    -- En este caso, id_autor de la tabla llibres se relaciona
    -- con id_autor de la tabla autors.
    -- REFERENCES indica la tabla y el campo al que apunta.
    -- Asi evitamos asignar un libro a un autor que no existe.

                         FOREIGN KEY (id_autor) REFERENCES autors(id_autor)

);


-- ==========================================================
-- 3. TABLA USUARIS
-- ==========================================================

-- Esta tabla almacena los datos de las personas
-- que utilizan la biblioteca y pueden pedir libros prestados.

CREATE TABLE usuaris (

    -- Identificador único de cada usuario.
    -- AUTO_INCREMENT genera automáticamente un ID nuevo.
    -- PRIMARY KEY establece la clave primaria.

                         id_usuari INT AUTO_INCREMENT PRIMARY KEY,

    -- Guarda el nombre del usuario.
    -- VARCHAR(100) permite un máximo de 100 caracteres.
    -- NOT NULL obliga a introducir el nombre.

                         nom VARCHAR(100) NOT NULL,

    -- Guarda el correo electrónico del usuario.
    -- VARCHAR(100) permite hasta 100 caracteres.
    -- NOT NULL hace que sea obligatorio.
    -- UNIQUE impide que dos usuarios tengan el mismo correo.

                         correu VARCHAR(100) NOT NULL UNIQUE,

    -- Guarda la fecha en la que se registra el usuario.
    -- DATE almacena una fecha sin hora.
    -- DEFAULT (CURRENT_DATE) establece automáticamente
    -- la fecha actual del sistema si no se indica otra.
    -- CURRENT_DATE devuelve la fecha del día actual.

                         data_registre DATE DEFAULT (CURRENT_DATE),

    -- Guarda la fecha de nacimiento del usuario.
    -- DATE permite almacenar día, mes y año.
    -- NOT NULL obliga a introducir esta información.
    -- Se podrá utilizar posteriormente para comprobar
    -- que el usuario sea mayor de edad.

                         data_naixement DATE NOT NULL

);


-- ==========================================================
-- 4. TABLA PRESTECS
-- ==========================================================

-- Esta tabla almacena la información general de cada préstamo.
-- Cada préstamo pertenece a un usuario y puede contener
-- uno o varios libros mediante la tabla de detalles.

CREATE TABLE prestecs (

    -- Identificador único de cada préstamo.
    -- AUTO_INCREMENT genera el ID automáticamente.
    -- PRIMARY KEY establece la clave primaria.

                          id_prestec INT AUTO_INCREMENT PRIMARY KEY,

    -- Guarda la fecha en la que se realiza el préstamo.
    -- DATE almacena solamente la fecha.
    -- DEFAULT (CURRENT_DATE) establece automáticamente
    -- la fecha actual si no indicamos ninguna.

                          data_prestec DATE DEFAULT (CURRENT_DATE),

    -- ENUM permite seleccionar un valor de una lista cerrada.
    -- En este caso, el préstamo solamente puede tener
    -- uno de estos tres estados:
    -- 'Actiu', 'Retornat' o 'Retardat'.
    -- DEFAULT 'Actiu' hace que todos los préstamos nuevos
    -- comiencen automáticamente con el estado 'Actiu'.

                          estat ENUM('Actiu', 'Retornat', 'Retardat') DEFAULT 'Actiu',

    -- Guarda el identificador del usuario que realiza
    -- el préstamo.
    -- NOT NULL indica que es obligatorio asignar un usuario.
    -- Este campo será una clave foránea.

                          id_usuari INT NOT NULL,

    -- Esta clave foránea relaciona la tabla préstecs
    -- con la tabla usuaris.
    -- Id_usuari debe existir previamente en la tabla usuaris.
    -- De esta manera, no se pueden crear préstamos
    -- asociados a usuarios que no existen.

                          FOREIGN KEY (id_usuari) REFERENCES usuaris(id_usuari)

);


-- ==========================================================
-- 5. TABLA DETALLS_PRESTEC
-- ==========================================================

-- Esta tabla guarda los libros concretos que forman parte
-- de cada préstamo.
-- Sirve para que un mismo préstamo pueda incluir
-- varios libros diferentes.

CREATE TABLE detalls_prestec (

    -- Identificador único de cada detalle del préstamo.
    -- AUTO_INCREMENT genera automáticamente el ID.
    -- PRIMARY KEY establece la clave primaria.

                                 id_detall INT AUTO_INCREMENT PRIMARY KEY,

    -- Guarda el identificador del préstamo al que pertenece
    -- este detalle.
    -- NOT NULL indica que siempre debe existir un préstamo.
    -- Es una clave foránea que apunta a la tabla préstecs.

                                 id_prestec INT NOT NULL,

    -- Guarda el identificador del libro que se incluye
    -- en este detalle del préstamo.
    -- NOT NULL indica que siempre debe existir un libro.
    -- Es una clave foránea que apunta a la tabla llibres.

                                 id_llibre INT NOT NULL,

    -- Guarda la fecha límite en la que se debe devolver
    -- el libro a la biblioteca.
    -- DATE almacena una fecha sin hora.
    -- NOT NULL obliga a establecer una fecha prevista.

                                 data_devolucio_prevista DATE NOT NULL,

    -- Guarda la fecha en la que el libro se devuelve realmente.
    -- DATE almacena una fecha sin hora.
    -- No tiene NOT NULL porque inicialmente el libro
    -- todavía no se ha devuelto.
    -- Por tanto, puede quedarse vacío (NULL) hasta la devolución.

                                 data_devolucio_real DATE,

    -- Esta clave foránea relaciona los detalles con los préstamos.
    -- El id_prestec debe existir en la tabla préstecs.
    -- Asi sabemos a qué préstamo pertenece cada libro.

                                 FOREIGN KEY (id_prestec) REFERENCES prestecs(id_prestec),

    -- Esta clave foránea relaciona los detalles con los libros.
    -- El id_llibre debe existir en la tabla llibres.
    -- Asi evitamos incluir en un préstamo un libro inexistente.

                                 FOREIGN KEY (id_llibre) REFERENCES llibres(id_llibre)

);


-- ==========================================================
-- 6. TABLA MOVIMENTS_HISTORICS
-- ==========================================================

-- Esta tabla funciona como un registro histórico o de auditoria.
-- Su funcion es guardar los movimientos que se realizan
-- con los libros, como los prestamos y las devoluciones.
-- De esta manera podemos consultar que ha pasado con cada libro
-- y cuando se ha producido cada movimiento.

CREATE TABLE moviments_historicos (

    -- Identificador único de cada movimiento histórico.
    -- AUTO_INCREMENT genera un número nuevo automáticamente.
    -- PRIMARY KEY identifica de forma unica cada registro.

                                        id_moviment INT AUTO_INCREMENT PRIMARY KEY,

    -- Guarda el identificador del libro sobre el que
    -- se ha realizado el movimiento.
    -- INT almacena un número entero.
    -- NOT NULL obliga a indicar un llibre.
    -- Este campo funciona como clave foránea.

                                        id_llibre INT NOT NULL,

    -- ENUM permite seleccionar un tipo de movimiento
    -- de una lista de valores permitidos.
    -- En este caso solamente puede ser:
    -- 'PRESTEC' o 'DEVOLUCIO'.
    -- NOT NULL obliga a indicar el tipo de movimiento.

                                        tipo_movimiento ENUM('PRESTEC', 'DEVOLUCIO') NOT NULL,

    -- TIMESTAMP almacena la fecha y la hora del movimiento.
    -- DEFAULT CURRENT_TIMESTAMP establece automáticamente
    -- el momento actual del sistema cuando se inserta
    -- un nuevo registro en el histórico.

                                        fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Esta clave foránea relaciona el histórico
    -- con la tabla llibres.
    -- id_llibre hace referencia a id_llibre de la tabla llibres.
    -- Asi podemos saber a qué libro corresponde cada movimiento.

                                        FOREIGN KEY (id_llibre) REFERENCES llibres(id_llibre)

);
