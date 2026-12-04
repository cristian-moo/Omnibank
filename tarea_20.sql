WITH RECURSIVE jerarquia AS (
    SELECT
        unit_id,
        parent_unit_id,
        0 AS depth
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT
        u.unit_id,
        u.parent_unit_id,
        j.depth + 1
    FROM core.review_units u
    JOIN jerarquia j
        ON u.parent_unit_id = j.unit_id
)
CYCLE unit_id SET is_cycle USING ruta
SELECT
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM jerarquia;
