# outer-joins-ministore

LEFT, RIGHT y FULL OUTER JOIN sobre el catálogo de productos y el historial de ventas de MiniStore, para auditar inconsistencias entre ambas tablas.

## Contenido

- `schema.sql` — crea las tablas `productos` y `ventas` y carga los datos de prueba (incluye 2 productos nunca vendidos y 1 venta con `producto_id` inexistente).
- `soluciones.sql` — las tres consultas con outer joins.
- Este README, con las respuestas a las preguntas de negocio.

## ¿Por qué usaste LEFT JOIN para la Consulta 1 y no INNER JOIN?

Porque la pregunta es "¿qué productos **nunca** fueron vendidos?", y eso exige ver productos que **no tienen ninguna fila correspondiente** en `ventas`. Un `INNER JOIN` solo devuelve filas donde hay coincidencia en ambas tablas, así que un producto sin ventas simplemente desaparecería del resultado — nunca aparecería como "sin ventas", directamente no estaría.

Con `LEFT JOIN productos → ventas`, `productos` es la tabla de la izquierda y se garantiza que las 9 filas de productos estén presentes en el resultado, tengan o no venta asociada. Para los productos 108 (Hub USB-C) y 109 (Parlante Bluetooth), como no hay ninguna fila de `ventas` que haga match, SQL completa las columnas de `ventas` (`venta_id`, `cantidad`, `fecha_venta`) con `NULL`. El `WHERE v.venta_id IS NULL` al final filtra exactamente esos dos casos.

**Qué se perdería con INNER JOIN:** los productos 108 y 109 no aparecerían en absoluto, ni con NULL ni de ninguna otra forma — el resultado tendría como máximo 9 filas (una por cada venta que sí matchea), y la pregunta de negocio ("¿qué productos no se vendieron?") quedaría sin respuesta porque esos productos simplemente no están en la intersección de ambas tablas.

## ¿Por qué usaste RIGHT JOIN para la Consulta 2? ¿Qué tabla está a la izquierda y cuál a la derecha?

La pregunta es la inversa de la anterior: "¿hay ventas con un producto que no existe en el catálogo?". Ahora lo que necesito es que **ninguna fila de `ventas` se pierda**, incluso si no tiene producto asociado.

En mi consulta, `productos` sigue siendo la tabla de la izquierda (la que aparece en el `FROM`) y `ventas` es la tabla de la derecha (la que aparece en el `RIGHT JOIN`). Con `RIGHT JOIN`, SQL garantiza que **todas** las filas de la tabla de la derecha (`ventas`, las 10 filas) estén en el resultado, aunque no tengan match del lado izquierdo (`productos`). La venta 10 tiene `producto_id = 999`, que no existe en `productos`, así que esa fila aparece igual, con las columnas de `productos` (incluido `producto_id` de `productos` y `nombre`) en `NULL`. El `WHERE p.producto_id IS NULL` aísla esa única fila huérfana.

Podría haber escrito lo mismo con `ventas` a la izquierda y un `LEFT JOIN` hacia `productos` — el resultado sería idéntico, porque lo que importa es cuál tabla queda del lado que "no se puede perder", no el nombre del JOIN en sí.

## ¿Qué representan los valores NULL en cada resultado?

Un `NULL` en una columna de la tabla "secundaria" de un outer join significa **"no hay ninguna fila correspondiente del otro lado"** — no es un dato faltante por error de carga, es la ausencia real de una relación.

- **Consulta 1:** cuando `v.venta_id` es `NULL`, significa que ese producto (108 o 109) no tiene ninguna fila en `ventas` que lo referencie como `producto_id`. En términos de negocio: ese producto está en el catálogo pero nunca se vendió, ni una sola unidad, en todo el período cargado.
- **Consulta 2:** cuando `p.producto_id` (de la tabla `productos`) es `NULL`, significa que el `producto_id` que trae esa venta (999, en la venta 10) no existe en el catálogo. En términos de negocio: es una venta con un error de integridad de datos — alguien registró una venta apuntando a un producto que no está dado de alta, probablemente un typo o un producto dado de baja sin limpiar las ventas asociadas.

## ¿Cuándo usarías FULL OUTER JOIN en un caso real de negocio?

Lo usaría en cualquier auditoría de calidad de datos donde necesito ver **ambos tipos de inconsistencia al mismo tiempo**, sin tener que correr dos consultas separadas: productos sin ventas y ventas sin producto, en una sola vista. Es el caso típico de una revisión mensual de integridad entre un catálogo maestro y una tabla transaccional — por ejemplo, antes de migrar datos a un nuevo sistema, o antes de conectar las tablas a un dashboard de Power BI, conviene correr un `FULL OUTER JOIN` una vez para detectar de entrada todos los huecos de ambos lados (productos huérfanos de ventas y ventas huérfanas de productos), en vez de descubrirlos de a uno con reportes separados.
