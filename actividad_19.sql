CREATE TABLE IF NOT EXISTS core.review_units (
    unit_id integer PRIMARY KEY,
    parent_unit_id integer REFERENCES core.review_units (unit_id),
    unit_name text NOT NULL
);

INSERT INTO core.review_units (unit_id, parent_unit_id, unit_name)
VALUES
    (1, NULL, 'Central'),
    (2, 1, 'Revision norte'),
    (3, 1, 'Revision sur'),
    (4, 2, 'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

WITH RECURSIVE jerarquia AS (
    SELECT
        unit_id,
        unit_name,
        parent_unit_id,
        0 AS profundidad,
        unit_id::text AS ruta
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT
        u.unit_id,
        u.unit_name,
        u.parent_unit_id,
        j.profundidad + 1,
        j.ruta || '->' || u.unit_id::text
    FROM core.review_units u
    JOIN jerarquia j
        ON u.parent_unit_id = j.unit_id
)
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad,
    ruta
FROM jerarquia
ORDER BY profundidad, unit_id;
