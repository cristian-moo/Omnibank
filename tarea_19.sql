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

fix:

WITH RECURSIVE lineage AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth
 FROM core.review_units WHERE unit_id=4
 UNION ALL
 SELECT parent.unit_id,parent.parent_unit_id,parent.unit_name,lineage.depth+1
 FROM core.review_units parent JOIN lineage ON lineage.parent_unit_id=parent.unit_id
 WHERE lineage.depth < 10
)
SELECT unit_id,unit_name,depth FROM lineage ORDER BY depth;

lo que aprendi:
Aprendí a consultar un linaje ascendente partiendo de una unidad específica (unit_id = 4) mediante una recursión hacia el registro padre, rastreando su profundidad, ruta y cantidad total de unidades en el linaje.
