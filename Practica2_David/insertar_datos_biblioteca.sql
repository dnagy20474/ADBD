
-- ==========================================================
-- PROYECTO: BIBLIOTECA
-- ARCHIVO: insertar_datos_biblioteca.sql
-- DESCRIPCIÓN:
-- Inserta datos iniciales para poder probar la aplicación Java.
-- ==========================================================

USE biblioteca;

-- ----------------------------------------------------------
-- 1. INSERTAR AUTORES
-- ----------------------------------------------------------

INSERT INTO autores (nombre, nacionalidad) VALUES
       ('Stephen King', 'Estadounidense'),
       ('J. K. Rowling', 'Británica'),
       ('Miguel de Cervantes', 'Española'),
       ('George Orwell', 'Británica'),
       ('Agatha Christie', 'Británica');

-- ----------------------------------------------------------
-- 2. INSERTAR USUARIOS
-- ----------------------------------------------------------

INSERT INTO usuarios (nombre, correo, fecha_nacimiento) VALUES
        ('Carlos Martínez', 'carlos@email.com', '1995-04-12'),
        ('Laura Sánchez', 'laura@email.com', '1998-09-20'),
        ('David Fernández', 'david@email.com', '1990-02-15');

-- ----------------------------------------------------------
-- 3. INSERTAR LIBROS DE EJEMPLO
-- ----------------------------------------------------------

INSERT INTO libros (titulo, isbn, anio_publicacion, id_autor) VALUES
          ('It', '9780450411434', 1986,
           (SELECT id_autor FROM autores WHERE nombre = 'Stephen King')),

          ('Harry Potter y la piedra filosofal', '9788478884452', 1997,
           (SELECT id_autor FROM autores WHERE nombre = 'J. K. Rowling')),

          ('Don Quijote de la Mancha', '9788424116677', 1605,
           (SELECT id_autor FROM autores WHERE nombre = 'Miguel de Cervantes')),

          ('1984', '9780451524935', 1949,
           (SELECT id_autor FROM autores WHERE nombre = 'George Orwell')),

          ('Asesinato en el Orient Express', '9780062693662', 1934,
           (SELECT id_autor FROM autores WHERE nombre = 'Agatha Christie'));

-- ----------------------------------------------------------
-- FIN DEL SCRIPT
-- ----------------------------------------------------------