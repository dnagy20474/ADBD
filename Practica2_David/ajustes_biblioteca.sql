-- Ejecutar después de crear la base de datos y los triggers.
USE biblioteca;

-- La tabla original no tenía ningún campo para controlar si un libro
-- se puede prestar. Añadimos el campo que necesita la opción 9.
ALTER TABLE libros
    ADD COLUMN disponible BOOLEAN NOT NULL DEFAULT TRUE
    AFTER id_autor;