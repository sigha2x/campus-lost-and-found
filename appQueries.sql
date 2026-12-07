-- Application queries for the Campus Lost and Found system (very useful for backend implementation + testing


-- Simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;


-- Run this to display all currently available items

SELECT
    fi.item_id,
    fi.item_name,
    fi.description,
    c.category_name,
    l.building_name,
    l.area_details,
    fi.date_found,
    fi.date_posted,
    u.first_name,
    u.last_name,
    fi.image_url,
    fi.status
FROM found_items fi
JOIN categories c ON fi.category_id = c.category_id JOIN locations l ON fi.location_id = l.location_id JOIN users u ON fi.posted_by = u.user_id 
WHERE fi.status = 'Currently Available' ORDER BY fi.date_posted DESC;


-- Example queries that shows how you can find a certain item with something in its name 

SELECT * FROM found_items WHERE item_name ILIKE '%phone%';
SELECT * FROM found_items WHERE item_name ILIKE '%bottle%';
SELECT * FROM found_items WHERE item_name ILIKE '%president of the united states%';
SELECT * FROM found_items WHERE item_name ILIKE '%calculator%' or item_name ILIKE '%jacket';


-- How you can filter by a category

SELECT fi.*, c.category_name
FROM found_items fi
JOIN categories c ON fi.category_id = c.category_id
WHERE c.category_name = 'Technology' or c.category_name = 'Clothing';


-- Filtering items via building name

SELECT fi.*, l.building_name
FROM found_items fi
JOIN locations l ON fi.location_id = l.location_id
WHERE l.building_name = 'Swirbul Library';


-- Displays currently active lost reports

SELECT
    lr.report_id,
    lr.item_name,
    lr.description,
    c.category_name,
    l.building_name,
    lr.date_lost,
    u.first_name,
    u.last_name,
    lr.status
FROM lost_reports lr
JOIN categories c ON lr.category_id = c.category_id
LEFT JOIN locations l ON lr.location_id = l.location_id
JOIN users u ON lr.submitted_by = u.user_id
WHERE lr.status = 'Active'
ORDER BY lr.date_submitted DESC;


-- Displays a lost report that is submitted by someone specific (you can replace 5 with the ID you want to view)

SELECT *
FROM lost_reports
WHERE submitted_by = 5;


-- Display a claim that is for a particular found item (you can replace 1 with the ID you want to view)

SELECT
    ic.claim_id,
    fi.item_name,
    u.first_name,
    u.last_name,
    ic.claim_message,
    ic.status,
    ic.date_submitted
FROM item_claims ic
JOIN found_items fi ON ic.item_id = fi.item_id
JOIN users u ON ic.user_id = u.user_id
WHERE fi.item_id = 1;


-- Display a claim that was submitted by a specific user (you can replace 2 with the ID you want to view)

SELECT
    ic.claim_id,
    fi.item_name,
    ic.claim_message,
    ic.status,
    ic.date_submitted
FROM item_claims ic
JOIN found_items fi ON ic.item_id = fi.item_id
WHERE ic.user_id = 2;


-- An actual update statement where item status is updated
-- Example: use the actual item ID

UPDATE found_items
SET status = 'Claim Ongoing'
WHERE item_id = 1;


-- An actual update statement where claim status is updated
-- Example: use the actual claim ID

UPDATE item_claims
SET status = 'Approved'
WHERE claim_id = 1;


-- Displaying users (students for now if you would like, add some testing admins and moderators)

SELECT
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    r.role_name,
    u.active_status,
    u.last_login
FROM users u
JOIN roles r ON u.role_id = r.role_id
ORDER BY u.user_id;


-- General stats for admin dashboard

select (SELECT COUNT(*) FROM users WHERE active_status = TRUE)
        AS active_users, (SELECT COUNT(*) FROM found_items
     WHERE status = 'Currently Available')
        AS available_items, (SELECT COUNT(*) FROM lost_reports
     WHERE status = 'Active')
        AS active_lost_reports, (SELECT COUNT(*) FROM item_claims
     WHERE status = 'Pending')
        AS pending_claims;
