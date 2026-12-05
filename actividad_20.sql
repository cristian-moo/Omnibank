WITH RECURSIVE jerarquia AS (
    SELECT
        unit_id,
        unit_name,
        parent_unit_id,
        0 AS profundidad
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT
        u.unit_id,
        u.unit_name,
        u.parent_unit_id,
        j.profundidad + 1
    FROM core.review_units u
    JOIN jerarquia j
        ON u.parent_unit_id = j.unit_id
)
CYCLE unit_id SET es_ciclo USING ruta
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad,
    es_ciclo,
    ruta
FROM jerarquia
ORDER BY profundidad, unit_id;

WITH RECURSIVE jerarquia AS (
    SELECT unit_id, parent_unit_id, 0 AS profundidad
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT u.unit_id, u.parent_unit_id, j.profundidad + 1
    FROM core.review_units u
    JOIN jerarquia j
        ON u.parent_unit_id = j.unit_id
)
CYCLE unit_id SET es_ciclo USING ruta
SELECT
    COUNT(*) AS total_unidades,
    COUNT(*) FILTER (WHERE NOT es_ciclo) AS unidades_sin_ciclo,
    COUNT(*) FILTER (WHERE es_ciclo) AS unidades_con_ciclo,
    MAX(profundidad) AS profundidad_maxima
FROM jerarquia;

WITH RECURSIVE aristas (origen, destino) AS (
    VALUES (1, 2), (2, 3), (3, 1), (3, 4)
),
recorrido (nodo) AS (
    SELECT 1
    UNION ALL
    SELECT a.destino
    FROM recorrido r
    JOIN aristas a
        ON a.origen = r.nodo
)
CYCLE nodo SET es_ciclo USING ruta
SELECT
    nodo,
    es_ciclo,
    ruta
FROM recorrido;

fix:
-- Catálogo real: ningún nodo debería quedar marcado como ciclo.
WITH RECURSIVE walk AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth
 FROM core.review_units WHERE unit_id=1
 UNION ALL
 SELECT u.unit_id,u.parent_unit_id,u.unit_name,w.depth+1
 FROM core.review_units u JOIN walk w ON u.parent_unit_id=w.unit_id
)
CYCLE unit_id SET is_cycle USING path
SELECT unit_id,unit_name,depth,is_cycle,path FROM walk ORDER BY depth,unit_id;

-- Control positivo aislado; las aristas no se insertan en core.
WITH RECURSIVE edges(parent_id,child_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), walk(id,depth) AS (
 SELECT 1,0
 UNION ALL
 SELECT e.child_id,w.depth+1
 FROM edges e JOIN walk w ON e.parent_id=w.id
)
CYCLE id SET is_cycle USING path
SELECT id,depth,is_cycle,path FROM walk ORDER BY depth,id;

lo que aprendi:
Aprendí a usar la cláusula CYCLE ... SET ... USING dentro de una CTE recursiva para detectar ciclos en estructuras jerárquicas y grafos (aristas y recorrido), además de resumir totales, máximos de profundidad y registros con o sin ciclo mediante COUNT(*) FILTER (...).


