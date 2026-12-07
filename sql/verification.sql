
-- 1. Check all 7 tables exist
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- 2. Check user roles
SELECT * FROM roles;


-- 3. Check item categories
SELECT * FROM categories;


-- 4. Check campus locations
SELECT * FROM locations
ORDER BY building_name;


-- 5. Count records in each lookup table
SELECT
    (SELECT COUNT(*) FROM roles) AS total_roles,
    (SELECT COUNT(*) FROM categories) AS total_categories,
    (SELECT COUNT(*) FROM locations) AS total_locations;
