CREATE DATABASE biblioteca;

-- 1. TAULA AUTORS

CREATE TABLE autors (

    id_autor INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    nacionalitat VARCHAR(50) DEFAULT 'Desconeguda'
);


-- 2. TAULA LLIBRES

CREATE TABLE llibres (

    id_llibre INT AUTO_INCREMENT PRIMARY KEY,
    titol VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    any_publicacio INT NOT NULL,
    id_autor INT NOT NULL,

    FOREIGN KEY (id_autor) REFERENCES autors(id_autor)
);


-- 3. TAULA USUARIS

CREATE TABLE usuaris (

    id_usuari INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    correu VARCHAR(100) NOT NULL UNIQUE,
    data_registre DATE DEFAULT (CURRENT_DATE),
    data_naixement DATE NOT NULL
);


-- 4. TAULA PRESTECS

CREATE TABLE prestecs (

    id_prestec INT AUTO_INCREMENT PRIMARY KEY,
    data_prestec DATE DEFAULT (CURRENT_DATE),
    estat ENUM('Actiu', 'Retornat', 'Retardat') DEFAULT 'Actiu',
    id_usuari INT NOT NULL,

    FOREIGN KEY (id_usuari) REFERENCES usuaris(id_usuari)
);


-- 5. TAULA DETALLS_PRESTEC

CREATE TABLE detalls_prestec (

    id_detall INT AUTO_INCREMENT PRIMARY KEY,
    id_prestec INT NOT NULL,
    id_llibre INT NOT NULL,
    data_devolucio_prevista DATE NOT NULL,
    data_devolucio_real DATE,

    FOREIGN KEY (id_prestec) REFERENCES prestecs(id_prestec),
    FOREIGN KEY (id_llibre) REFERENCES llibres(id_llibre)
);


-- 6. Tabla movimientos_historicos.

CREATE TABLE movimientos_historicos (

    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_libro INT NOT NULL,
    tipo_movimiento ENUM('PRESTAMO', 'DEVOLUCION') NOT NULL,
    fecha_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_libro) REFERENCES llibres(id_llibre)
);