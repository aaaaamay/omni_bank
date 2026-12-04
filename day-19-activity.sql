CREATE TABLE IF NOT EXISTS core.review_units (
    unit_id Integer PRIMARY KEY,
    parent_unit_id Integer REFERENCES core.review_units(unit_id),
    unit_name Text NOT NULL
);

INSERT INTO core.review_units (unit_id, parent_unit_id, unit_name)
VALUES (1, NULL, 'Central'), (2, 1, 'Revision norte'), (3, 1, 'Revision sur'), (4, 2, 'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

WITH RECURSIVE tree AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 as depth, ARRAY[unit_id] AS route 
    FROM core.review_units WHERE unit_id  = 1
    UNION ALL
    SELECT ru.unit_id, ru.parent_unit_id, ru.unit_name, t.depth + 1, t.route || ru.unit_id
    FROM core.review_units ru
    JOIN tree t ON ru.parent_unit_id = t.unit_id
)

SELECT unit_id, parent_unit_id, unit_name, depth, route
FROM tree
ORDER BY depth, unit_id;