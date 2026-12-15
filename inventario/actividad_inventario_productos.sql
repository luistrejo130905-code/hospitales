-- ============================================================================
-- actividad_inventario_productos.sql
-- Descripción: Práctica independiente de inventario distribuido (18 y 20 nov)
--              separada del proyecto de red hospitalaria.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. TABLA Y DATOS LOCALES (SUCURSAL CHALCO)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.productos_locales (
    id_producto INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    existencia INTEGER NOT NULL CHECK (existencia >= 0),
    precio NUMERIC(10,2) NOT NULL CHECK (precio > 0)
);

INSERT INTO public.productos_locales (nombre, categoria, existencia, precio)
VALUES
    ('Laptop ASUS Vivobook', 'computadoras', 14, 12890),
    ('Webcam Logitech', 'accesorios', 22, 1499),
    ('Impresora multifuncional HP', 'impresoras', 9, 3890),
    ('Monitor Samsung', 'monitores', 11, 5650),
    ('Hub USB-C Anker', 'accesorios', 35, 890);

-- ----------------------------------------------------------------------------
-- 2. CONFIGURACIÓN EN SERVIDOR REMOTO (SUPABASE - SUCURSAL CENTRO)
-- ----------------------------------------------------------------------------
-- Ejecutar este bloque en Supabase:
/*
INSERT INTO public.productos_remotos (nombre, categoria, existencia, precio)
VALUES
    ('Desktop HP', 'computadoras', 10, 14200),
    ('Audífonos con micrófono HyperX', 'accesorios', 30, 1650),
    ('Impresora láser Brother', 'impresoras', 7, 3490),
    ('Monitor LG UltraGear', 'monitores', 18, 4150),
    ('MacBook Air 13', 'computadoras', 6, 23999);

CREATE ROLE lector_fdw WITH LOGIN PASSWORD '12345';

GRANT CONNECT ON DATABASE postgres TO lector_fdw;
GRANT USAGE ON SCHEMA public TO lector_fdw;
GRANT SELECT, UPDATE, DELETE ON TABLE public.productos_remotos TO lector_fdw;
*/

-- ----------------------------------------------------------------------------
-- 3. CONFIGURACIÓN DE POSTGRES_FDW EN LOCAL
-- ----------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS postgres_fdw;

SELECT extname, extversion
FROM pg_extension
WHERE extname = 'postgres_fdw';

CREATE SERVER IF NOT EXISTS supabase_inventario
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (
        host 'aws-1-us-west-2.pooler.supabase.com',
        port '5432',
        dbname 'postgres',
        sslmode 'require'
    );

SELECT srvname, srvoptions FROM pg_foreign_server;

CREATE USER MAPPING IF NOT EXISTS FOR postgres
    SERVER supabase_inventario
    OPTIONS (
        user 'lector_fdw.tmqeapodhgbqqdilwqur',
        password '12345'
    );

CREATE SCHEMA IF NOT EXISTS nube;

IMPORT FOREIGN SCHEMA public
    LIMIT TO (productos_remotos)
    FROM SERVER supabase_inventario
    INTO nube;

SELECT
    foreign_table_schema,
    foreign_table_name,
    foreign_server_name
FROM information_schema.foreign_tables;

SELECT * FROM nube.productos_remotos;

-- ----------------------------------------------------------------------------
-- 4. VISTA GENERAL DE INVENTARIO
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW inventario_general AS
SELECT
    'CHALCO'::TEXT AS sucursal,
    id_producto,
    nombre,
    categoria,
    existencia,
    precio
FROM public.productos_locales
UNION ALL
SELECT
    'CENTRO'::TEXT AS sucursal,
    id_producto,
    nombre,
    categoria,
    existencia,
    precio
FROM nube.productos_remotos;

SELECT * FROM inventario_general;

-- ----------------------------------------------------------------------------
-- 5. ACTIVIDAD 20 NOVIEMBRE 2026 - CONSULTAS Y DASHBOARD
-- ----------------------------------------------------------------------------

-- Cantidad de productos por sucursal
SELECT
    sucursal,
    SUM(existencia) AS total_productos
FROM inventario_general
GROUP BY sucursal;

-- Valor del inventario por sucursal
SELECT
    sucursal,
    SUM(existencia * precio) AS valor_inventario
FROM inventario_general
GROUP BY sucursal;

-- Productos con existencia menor a 10
SELECT *
FROM inventario_general
WHERE existencia < 10;

-- Producto con el precio más alto por sucursal
SELECT
    sucursal,
    nombre,
    precio
FROM inventario_general
WHERE (sucursal, precio) IN (
    SELECT sucursal, MAX(precio)
    FROM inventario_general
    GROUP BY sucursal
);

-- Comparar el precio de productos con el mismo nombre por sucursal
SELECT
    nombre,
    sucursal,
    precio
FROM inventario_general
WHERE nombre IN (
    SELECT nombre
    FROM inventario_general
    GROUP BY nombre
    HAVING COUNT(DISTINCT sucursal) > 1
);

-- Existencias totales por categoría
SELECT
    categoria,
    SUM(existencia) AS total_existencias
FROM inventario_general
GROUP BY categoria;

-- Clasificar productos por precio dentro de cada sucursal
SELECT
    sucursal,
    nombre,
    precio,
    RANK() OVER (PARTITION BY sucursal ORDER BY precio DESC) AS ranking_precio
FROM inventario_general
ORDER BY sucursal, ranking_precio;

-- Vista para dashboard de inventario distribuido
CREATE OR REPLACE VIEW dashboard_inventario AS
SELECT
    sucursal,
    COUNT(*) AS total_productos,
    SUM(existencia) AS total_existencias,
    ROUND(AVG(precio), 2) AS precio_promedio,
    SUM(existencia * precio) AS valor_total_inventario
FROM inventario_general
GROUP BY sucursal;
