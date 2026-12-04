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
