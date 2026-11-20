-- ============================================
-- Creación de la base de datos y tablas
-- ============================================
CREATE DATABASE IF NOT EXISTS tienda;

-- --------------------------------------------
-- Tabla USUARIOS
-- --------------------------------------------
CREATE TABLE USUARIOS (
      IdUsuario  INT AUTO_INCREMENT PRIMARY KEY,
      Nombre     VARCHAR(100) NOT NULL,
      Email      VARCHAR(150) NOT NULL,
      Moroso     TINYINT(1)   NOT NULL DEFAULT 0,
      FechaAlta  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
      FechaBaja  DATETIME     NULL
);

-- --------------------------------------------
-- Tabla PRODUCTOS
-- --------------------------------------------
CREATE TABLE PRODUCTOS (
       IdProducto     INT AUTO_INCREMENT PRIMARY KEY,
       CodigoProducto VARCHAR(50)   NOT NULL,
       Precio         DECIMAL(10,2) NOT NULL,
       FechaAlta      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- --------------------------------------------
-- Tabla PEDIDOS (N pedidos -> 1 usuario)
-- --------------------------------------------
CREATE TABLE PEDIDOS (
         IdPedido    INT AUTO_INCREMENT PRIMARY KEY,
         IdUsuario   INT        NOT NULL,
         Anulado     TINYINT(1) NOT NULL DEFAULT 0,
         FechaPedido DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,

         CONSTRAINT FK_Pedidos_Usuarios
             FOREIGN KEY (IdUsuario) REFERENCES USUARIOS (IdUsuario)
);

-- --------------------------------------------
-- Tabla PEDIDOS_LINEAS (N líneas -> 1 pedido, N líneas -> 1 producto)
-- --------------------------------------------
CREATE TABLE PEDIDOS_LINEAS (
        IdPedidoLinea INT AUTO_INCREMENT PRIMARY KEY,
        IdPedido      INT NOT NULL,
        Cantidad      INT NOT NULL DEFAULT 1,
        IdProducto    INT NOT NULL,
        CONSTRAINT FK_PedidosLineas_Pedidos
            FOREIGN KEY (IdPedido) REFERENCES PEDIDOS (IdPedido),
        CONSTRAINT FK_PedidosLineas_Productos
            FOREIGN KEY (IdProducto) REFERENCES PRODUCTOS (IdProducto)
) ENGINE=InnoDB;

-- --------------------------------------------
-- Tabla FACTURAS (N facturas -> 1 pedido)
-- --------------------------------------------
CREATE TABLE FACTURAS (
      IdFactura    INT AUTO_INCREMENT PRIMARY KEY,
      IdPedido     INT           NOT NULL,
      TotalFactura DECIMAL(10,2) NOT NULL,
      Fecha        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
      CONSTRAINT FK_Facturas_Pedidos
          FOREIGN KEY (IdPedido) REFERENCES PEDIDOS (IdPedido)
) ENGINE=InnoDB;