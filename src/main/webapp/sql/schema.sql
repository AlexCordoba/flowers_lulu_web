-- ============================================================
-- Floristeria Lulu - Script de base de datos
-- Puerto: 3306 | Base de datos: flores_lulu_web
-- ============================================================

CREATE DATABASE IF NOT EXISTS flores_lulu_web
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE flores_lulu_web;

-- ------------------------------------------------------------
-- Tabla: productos
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS productos (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    nombre         VARCHAR(100)   NOT NULL,
    tipo           VARCHAR(50)    NOT NULL,
    descripcion    TEXT,
    precio_costo   DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    precio_venta   DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    stock          INT            NOT NULL DEFAULT 0,
    stock_minimo   INT            NOT NULL DEFAULT 5,
    activo         TINYINT(1)     NOT NULL DEFAULT 1,
    fecha_registro TIMESTAMP      DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Tabla: clientes
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS clientes (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    nombre            VARCHAR(100)  NOT NULL,
    email             VARCHAR(100),
    telefono          VARCHAR(20),
    direccion         TEXT,
    fecha_cumpleanos  DATE,
    fecha_registro    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Tabla: ventas
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ventas (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente  INT,
    fecha       TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    subtotal    DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    descuento   DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total       DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    metodo_pago VARCHAR(50)   NOT NULL DEFAULT 'efectivo',
    estado      VARCHAR(20)   NOT NULL DEFAULT 'completada',
    notas       TEXT,
    FOREIGN KEY (id_cliente) REFERENCES clientes(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Tabla: detalle_ventas
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS detalle_ventas (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    id_venta        INT            NOT NULL,
    id_producto     INT            NOT NULL,
    cantidad        INT            NOT NULL,
    precio_unitario DECIMAL(10,2)  NOT NULL,
    subtotal        DECIMAL(10,2)  NOT NULL,
    FOREIGN KEY (id_venta)    REFERENCES ventas(id)    ON DELETE CASCADE,
    FOREIGN KEY (id_producto) REFERENCES productos(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- Datos iniciales de ejemplo
-- ------------------------------------------------------------
INSERT INTO productos (nombre, tipo, descripcion, precio_costo, precio_venta, stock, stock_minimo) VALUES
('Rosa Roja',        'Flor',    'Rosa roja premium de tallo largo',         2500.00,  5000.00, 50, 10),
('Girasol',          'Flor',    'Girasol fresco de campo',                  1800.00,  4000.00, 30, 8),
('Orquidea Blanca',  'Planta',  'Orquidea phalaenopsis blanca en maceta',  15000.00, 35000.00, 10, 3),
('Tulipan Rosado',   'Flor',    'Tulipan importado color rosado',           3500.00,  7500.00, 25, 5),
('Ramo Primavera',   'Arreglo', 'Arreglo mixto de flores primaverales',   20000.00, 45000.00, 8,  2),
('Cinta Decorativa', 'Accesorio','Cinta de raso para arreglos',              500.00,  1500.00, 100,20),
('Lirio Blanco',     'Flor',    'Lirio oriental blanco fragante',           4000.00,  9000.00, 20, 5);

INSERT INTO clientes (nombre, email, telefono, direccion, fecha_cumpleanos) VALUES
('Ana Garcia',     'ana@email.com',    '3001234567', 'Calle 10 #5-20, Bogota',   '1990-03-15'),
('Carlos Lopez',   'carlos@email.com', '3109876543', 'Carrera 7 #45-12, Bogota', '1985-07-22'),
('Maria Torres',   'maria@email.com',  '3204567890', 'Av. 68 #23-45, Bogota',    '1995-12-01');
