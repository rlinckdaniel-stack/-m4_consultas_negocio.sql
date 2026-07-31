-- ============================================================
-- Pre-entrega M4 — Consultas SQL de negocio
-- Título: Extrayendo métricas clave con SQL
-- Base de datos: Ventas_Tech_DB
-- Tabla utilizada: ventas (id_cliente, id_producto, cantidad,
--                          precio_unitario, fecha_venta)
-- ============================================================


-- ------------------------------------------------------------
-- Consulta 1 — Resumen ejecutivo mensual
-- Total facturado, cantidad de pedidos y ticket promedio,
-- agrupados por mes.
-- ------------------------------------------------------------
SELECT
    MONTH(fecha_venta)                                         AS mes,
    SUM(cantidad * precio_unitario)                            AS total_facturado,
    COUNT(*)                                                   AS cantidad_pedidos,
    ROUND(SUM(cantidad * precio_unitario) / COUNT(*), 2)       AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- ------------------------------------------------------------
-- Consulta 2 — Ranking de productos
-- Top 5 de id_producto por total facturado, con unidades
-- vendidas y total generado.
-- ------------------------------------------------------------
SELECT TOP 5
    id_producto,
    SUM(cantidad)                       AS unidades_vendidas,
    SUM(cantidad * precio_unitario)     AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC;


-- ------------------------------------------------------------
-- Consulta 3 — Clientes recurrentes
-- id_cliente con más de un pedido, cantidad de pedidos y
-- total gastado.
-- ------------------------------------------------------------
SELECT
    id_cliente,
    COUNT(*)                            AS cantidad_pedidos,
    SUM(cantidad * precio_unitario)     AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- ------------------------------------------------------------
-- Consulta 4 — Meses por encima/por debajo del promedio
-- Total facturado por mes, etiquetado contra el promedio
-- mensual general.
-- ------------------------------------------------------------
SELECT
    MONTH(fecha_venta)                                         AS mes,
    SUM(cantidad * precio_unitario)                            AS total_facturado,
    CASE
        WHEN SUM(cantidad * precio_unitario) > (
            SELECT AVG(total_mes)
            FROM (
                SELECT SUM(cantidad * precio_unitario) AS total_mes
                FROM ventas
                GROUP BY MONTH(fecha_venta)
            ) AS totales_por_mes
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END                                                         AS comparacion_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- ============================================================
-- Hallazgos
-- ============================================================
-- 1. El producto 1 (Laptop Pro 15) concentra el 55.9% de la
--    facturación total ($3.600 de $6.444). Junto con el producto 3
--    (Monitor 4K 27") explican casi el 77% del total: la
--    facturación está muy concentrada en dos productos de alto
--    valor unitario, aunque no son los que más unidades mueven
--    (el producto 2, Mouse Inalámbrico, vende 13 unidades pero
--    aporta apenas el 5.6% del total).
-- 2. Los 5 clientes de la base hicieron exactamente 2 pedidos cada
--    uno: el 100% de la cartera cumple el criterio de "recurrente"
--    de la consulta 3. Con una muestra de 10 ventas, ese resultado
--    dice más sobre el tamaño de la carga de datos que sobre el
--    comportamiento real de compra — va a ser un indicador útil
--    recién con más volumen.
-- 3. Los 10 registros de ventas caen todos en marzo de 2024: la
--    consulta 4 solo tiene un mes para comparar contra el promedio
--    general (que es el mismo valor), así que la columna
--    'comparacion_promedio' no distingue nada todavía. Va a aportar
--    información real cuando la base tenga ventas de varios meses.
