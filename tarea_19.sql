WITH RECURSIVE linaje AS (
    SELECT
        unit_id,
        unit_name,
        parent_unit_id,
        0 AS profundidad,
        unit_id::text AS ruta
    FROM core.review_units
    WHERE unit_id = 4

    UNION ALL

    SELECT
        u.unit_id,
        u.unit_name,
        u.parent_unit_id,
        l.profundidad + 1,
        l.ruta || '->' || u.unit_id::text
    FROM core.review_units u
    JOIN linaje l
        ON u.unit_id = l.parent_unit_id
)
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad,
    ruta
FROM linaje
ORDER BY profundidad;

WITH RECURSIVE linaje AS (
    SELECT
        unit_id,
        parent_unit_id,
        0 AS profundidad
    FROM core.review_units
    WHERE unit_id = 4

    UNION ALL

    SELECT
        u.unit_id,
        u.parent_unit_id,
        l.profundidad + 1
    FROM core.review_units u
    JOIN linaje l
        ON u.unit_id = l.parent_unit_id
)
SELECT COUNT(*) AS total_unidades_linaje
FROM linaje;
