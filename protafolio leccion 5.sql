-- Tabla para el registro de usuarios
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre_completo VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla para el catálogo de productos
CREATE TABLE productos (
    id_producto SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL
);

-- Tabla para la cabecera de las compras
CREATE TABLE ventas (
    id_venta SERIAL PRIMARY KEY,
    id_usuario INT REFERENCES usuarios(id_usuario),
    fecha_venta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_final DECIMAL(10, 2) DEFAULT 0
);

-- Tabla para el detalle de cada producto en la compra
CREATE TABLE detalle_ventas (
    id_detalle SERIAL PRIMARY KEY,
    id_venta INT REFERENCES ventas(id_venta),
    id_producto INT REFERENCES productos(id_producto),
    cantidad INT NOT NULL,
    precio_unitario_historico DECIMAL(10, 2) NOT NULL
);


-- 2. POBLACIÓN DE DATOS (DML)
-- Insertar 5 Usuarios
INSERT INTO usuarios (nombre_completo, email, password) VALUES
('Juan Perez', 'juan@mail.com', 'hash_123'),
('Maria Gatica', 'maria@mail.com', 'hash_456'),
('Carlos Ruiz', 'cruiz@mail.com', 'hash_789'),
('Ana Lopez', 'alopez@mail.com', 'hash_abc'),
('Luis Silva', 'lsilva@mail.com', 'hash_def');

-- Insertar 5 Productos
INSERT INTO productos (nombre, precio, stock) VALUES
('Teclado Mecánico', 45000, 15),
('Mouse Gamer', 25000, 4), -- Stock Crítico
('Monitor 24"', 180000, 10),
('Audífonos Pro', 65000, 3), -- Stock Crítico
('Pad Mouse XL', 15000, 20);

-- Insertar Ventas previas para reportes (Simulación Noviembre 2025)
INSERT INTO ventas (id_usuario, fecha_venta, total_final) VALUES 
(1, '2025-11-10 14:30:00', 50000),
(2, '2025-11-15 09:00:00', 120000),
(1, '2025-05-20 18:20:00', 30000); -- Compra adicional para Juan (Usuario que más compra)


-- 3. CONSULTAS SOLICITADAS
-- A. Actualizar precio -20% por oferta de verano
UPDATE productos 
SET precio = precio * 0.80;

-- B. Listar productos con stock crítico (<= 5)
SELECT * FROM productos 
WHERE stock <= 5;

-- C. Simular compra de 3 productos, calcular subtotal, IVA y Total
-- Simularemos la compra de 1 Teclado, 1 Mouse y 1 Pad Mouse para el usuario 3
DO $$
DECLARE
    v_id_v INTEGER;
    v_subtotal DECIMAL(10,2);
    v_iva DECIMAL(10,2);
BEGIN
    -- 1. Creamos la venta
    INSERT INTO ventas (id_usuario) VALUES (3) RETURNING id_venta INTO v_id_v;

    -- 2. Agregamos los 3 productos al detalle
    INSERT INTO detalle_ventas (id_venta, id_producto, cantidad, precio_unitario_historico)
    VALUES 
    (v_id_v, 1, 1, (SELECT precio FROM productos WHERE id_producto = 1)),
    (v_id_v, 2, 1, (SELECT precio FROM productos WHERE id_producto = 2)),
    (v_id_v, 5, 1, (SELECT precio FROM productos WHERE id_producto = 5));

    -- 3. Calculamos subtotal e IVA (19%)
    SELECT SUM(cantidad * precio_unitario_historico) INTO v_subtotal 
    FROM detalle_ventas WHERE id_venta = v_id_v;
    
    v_iva := v_subtotal * 0.19;

    -- 4. Actualizamos el total de la venta
    UPDATE ventas SET total_final = v_subtotal + v_iva WHERE id_venta = v_id_v;

    -- Mostramos el resultado
    RAISE NOTICE 'Venta ID: %, Subtotal: %, IVA: %, Total: %', v_id_v, v_subtotal, v_iva, (v_subtotal + v_iva);
END $$;

-- D. Mostrar el total de ventas del mes de noviembre del 2025
SELECT SUM(total_final) AS recaudacion_noviembre_2025
FROM ventas
WHERE fecha_venta >= '2025-11-01' AND fecha_venta <= '2025-11-30 23:59:59';

-- E. Comportamiento de compra del usuario que más compras realizó en 2025
-- Se listan todos los productos comprados por ese usuario
SELECT 
    u.nombre_completo,
    v.fecha_venta,
    p.nombre AS producto,
    dv.cantidad,
    dv.precio_unitario_historico AS precio_pagado
FROM usuarios u
JOIN ventas v ON u.id_usuario = v.id_usuario
JOIN detalle_ventas dv ON v.id_venta = dv.id_venta
JOIN productos p ON dv.id_producto = p.id_producto
WHERE u.id_usuario = (
    SELECT id_usuario 
    FROM ventas 
    WHERE EXTRACT(YEAR FROM fecha_venta) = 2025
    GROUP BY id_usuario
    ORDER BY COUNT(id_venta) DESC
    LIMIT 1
);

select * from  usuarios;
select * from productos;
select * from ventas;
select * from detalle_ventas;