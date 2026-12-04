WITH RECURSIVE tree AS (
    SELECT unit_id, parent_unit_id, 0 AS depth
    FROM core.review_units WHERE parent_unit_id IS NULL
    UNION ALL
    SELECT ru.unit_id, ru.parent_unit_id, t.depth + 1
    FROM core.review_units ru JOIN tree t ON ru.parent_unit_id = t.unit_idq
)

CYCLE unit_id SET is_cycle USING path
SELECT COUNT(*) as rows, MAX(depth) as max_depth, COUNT(*) FILTER (WHERE is_cycle) as cycle_rows
FROM tree;

WITH RECURSIVE edges (origin, destination) AS (VALUES (1, 2), (2, 3), (3, 1), (1, 4)),
routes(node, depth, route) AS (
    SELECT 1 AS node, 0 AS depth, ARRAY[1] AS route
    UNION ALL 
    SELECT e.destination, r.depth + 1, r.route || e.destination
    FROM edges e JOIN routes r ON e.origin = r.node 
)

CYCLE node SET is_cycle USING path
SELECT COUNT(*) AS rows, MAX(depth) AS max_depth, COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM routes;