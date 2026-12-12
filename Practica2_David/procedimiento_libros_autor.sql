-- Ejecutar después de crear la base de datos.
USE biblioteca;

DROP PROCEDURE IF EXISTS libros_de_un_autor;

DELIMITER $$
CREATE PROCEDURE libros_de_un_autor(IN p_nombre_autor VARCHAR(100))
BEGIN
    SELECT l.id_libro, l.titulo, l.isbn, l.anio_publicacion,
           l.id_autor, a.nombre AS nombre_autor
    FROM libros l
    INNER JOIN autores a ON l.id_autor = a.id_autor
    WHERE a.nombre LIKE CONCAT('%', p_nombre_autor, '%')
    ORDER BY l.titulo;
END$$
DELIMITER ;
