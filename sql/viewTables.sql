-- Simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;



select * from roles r;

select * from users u;

select * from categories c;

select * from locations l order by building_name;

select * from found_items fi;

select * from lost_reports lr;

select * from item_claims ic;

-- In case wrong inserts happen, use: ALTER TABLE users ALTER COLUMN user_id RESTART WITH [number you want to start with] to be able to start from that index;





-- Simple way to check if all 7 tables are present
SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE' ORDER BY table_name;


-- Count all of the records in each lookup table to ensure they are correct
select (SELECT COUNT(*) FROM roles) AS total_roles, (SELECT COUNT(*) FROM categories) AS total_categories, (SELECT COUNT(*) FROM locations) AS total_locations;

-- Just to verify sample data
SELECT * FROM users ORDER BY user_id;
SELECT * FROM found_items ORDER BY item_id;
SELECT * FROM lost_reports ORDER BY report_id;
SELECT * FROM item_claims ORDER BY claim_id;