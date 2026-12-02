-- ══════════════════════════════════════════
-- MiniStore — Soluciones con Outer JOINs
-- Autor: Gisella Caballero
-- Fecha: 2026-12-02
-- ══════════════════════════════════════════

-- ── CONSULTA 1: LEFT JOIN ─────────────────
-- Pregunta de negocio: ¿Qué productos del catálogo nunca fueron vendidos?
-- productos es la tabla de la izquierda (FROM): devuelve TODOS sus productos,
-- tengan o no venta asociada. El WHERE aísla los que no tienen ninguna venta
-- (venta_id queda NULL porque no hubo match del lado de ventas).
SELECT
    p.producto_id,
    p.nombre,
    p.categoria,
    p.precio,
    v.venta_id,
    v.cantidad,
    v.fecha_venta
FROM productos p
LEFT JOIN ventas v ON p.producto_id = v.producto_id
WHERE v.venta_id IS NULL;


-- ── CONSULTA 2: RIGHT JOIN ────────────────
-- Pregunta de negocio: ¿Existen ventas registradas con productos
-- que no figuran en nuestro catálogo? (posible error de carga de datos)
-- productos sigue siendo la tabla de la izquierda (FROM) y ventas la de la
-- derecha (RIGHT JOIN): con RIGHT JOIN se devuelven TODAS las filas de ventas,
-- aunque no tengan producto asociado. El WHERE aísla esos registros huérfanos
-- (producto_id de productos queda NULL porque el 999 no existe en el catálogo).
SELECT
    v.venta_id,
    v.producto_id,
    v.cliente_id,
    v.cantidad,
    v.fecha_venta,
    p.nombre
FROM productos p
RIGHT JOIN ventas v ON p.producto_id = v.producto_id
WHERE p.producto_id IS NULL;


-- ── CONSULTA 3: FULL OUTER JOIN ───────────
-- Pregunta de negocio: vista completa de auditoría que muestre todos los
-- productos y todas las ventas sin perder ninguna fila, identificando tanto
-- productos sin ventas como ventas sin producto. Acá NO se filtra con WHERE:
-- el objetivo de esta consulta es justamente ver todo junto, matches y huérfanos.
SELECT
    p.producto_id,
    p.nombre,
    v.venta_id,
    v.producto_id AS producto_id_venta,
    v.cantidad,
    v.fecha_venta
FROM productos p
FULL OUTER JOIN ventas v ON p.producto_id = v.producto_id
ORDER BY p.producto_id, v.venta_id;

-- Nota: MySQL no soporta FULL OUTER JOIN de forma nativa. Para reproducir esta
-- consulta 3 en MySQL, se simula con:
-- SELECT ... FROM productos p LEFT JOIN ventas v ON p.producto_id = v.producto_id
-- UNION
-- SELECT ... FROM productos p RIGHT JOIN ventas v ON p.producto_id = v.producto_id;
