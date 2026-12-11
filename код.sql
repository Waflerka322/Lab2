ALTER TABLE groups ALTER COLUMN curator DROP NOT NULL;

INSERT INTO faculties (faculty_id, faculty_name, foundation_date, activity_type, max_students)
VALUES (11, 'Факультет теоретической физики', '1990-09-01', 'Научно-исследовательская', 350)
ON CONFLICT (faculty_id) DO NOTHING;

INSERT INTO groups (group_id, max_people, faculty_id, curator)
VALUES 
    ('25тф1-1', 25, 11, 'Орлов Сергей Иванович'),
    ('25тф1-2', 12, 11, NULL),
    ('24эу2-1', 14, 2, 'Васильева Мария Олеговна')
ON CONFLICT (group_id) DO NOTHING;


-- 1.
SELECT * 
FROM faculties 
WHERE activity_type = 'Техническая' 
  AND max_students > 200;

-- 2.
SELECT g.* 
FROM groups g
JOIN faculties f ON g.faculty_id = f.faculty_id
WHERE f.faculty_name = 'Факультет теоретической физики' 
  AND g.max_people > 20;


-- 3.
SELECT f.*, g.group_id, g.max_people, g.curator
INTO tech_faculties_groups
FROM faculties f
LEFT JOIN groups g ON f.faculty_id = g.faculty_id
WHERE f.activity_type = 'Техническая' 
  AND f.max_students > 200;

-- Проверка
SELECT * FROM tech_faculties_groups;


-- 4.
INSERT INTO tech_faculties_groups (
    faculty_id, faculty_name, foundation_date, activity_type, max_students, 
    group_id, max_people, curator
)
SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type, f.max_students, 
       g.group_id, g.max_people, g.curator
FROM groups g
JOIN faculties f ON g.faculty_id = f.faculty_id
WHERE g.max_people < 15;

-- Проверка
SELECT * FROM tech_faculties_groups;

-- 5. 
UPDATE tech_faculties_groups
SET group_id = 'Т' || SUBSTRING(group_id FROM 2)
WHERE activity_type = 'Техническая' 
  AND group_id IS NOT NULL;

-- Проверка
SELECT * FROM tech_faculties_groups;


-- 6.
DELETE FROM tech_faculties_groups
WHERE curator IS NULL OR TRIM(curator) = '';

-- Проверка 
SELECT * FROM tech_faculties_groups;


-- 7. 
SELECT 
    f.faculty_id,
    f.faculty_name,
    COUNT(g.group_id) AS groups_count,
    f.max_students AS max_faculty_students,
    COALESCE(SUM(g.max_people), 0) AS total_groups_capacity
FROM faculties f
LEFT JOIN groups g ON f.faculty_id = g.faculty_id
GROUP BY f.faculty_id, f.faculty_name, f.max_students
ORDER BY f.faculty_id;
