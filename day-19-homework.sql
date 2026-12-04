WITH RECURSIVE tree AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 as depth, ARRAY[unit_id] AS route 
    FROM core.review_units WHERE unit_id  = 4
    UNION ALL
    SELECT ru.unit_id, ru.parent_unit_id, ru.unit_name, t.depth + 1, t.route || ru.unit_id
    FROM core.review_units ru
    JOIN tree t ON t.parent_unit_id = ru.unit_id
)

SELECT unit_id, parent_unit_id, unit_name, depth, route
FROM tree
ORDER BY depth;