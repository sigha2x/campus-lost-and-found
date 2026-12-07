-- This file is needed to verify all relationships among tables to ensure correct functionality is present (foreign keys etc)

-- Simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;



-- Checking users and roles

SELECT
    u.user_id,
    u.first_name,
    u.last_name,
    u.email,
    r.role_name
FROM users u
JOIN roles r ON u.role_id = r.role_id;


-- 2. Checking found items + records (this is for people that have posted what they FOUND)

SELECT
    fi.item_id,
    fi.item_name,
    c.category_name,
    l.building_name,
    u.first_name AS posted_by_first_name,
    u.last_name AS posted_by_last_name
FROM found_items fi
JOIN categories c ON fi.category_id = c.category_id JOIN locations l ON fi.location_id = l.location_id JOIN users u ON fi.posted_by = u.user_id;


-- Checking the lost reports + records  (this is for people that have posted what they LOST)

SELECT
    lr.report_id,
    lr.item_name,
    c.category_name,
    l.building_name,
    u.first_name AS submitted_by_first_name,
    u.last_name AS submitted_by_last_name,
    fi.item_name AS matched_found_item
FROM lost_reports lr
JOIN categories c ON lr.category_id = c.category_id LEFT JOIN locations l ON lr.location_id = l.location_id
JOIN users u ON lr.submitted_by = u.user_id LEFT JOIN found_items fi
    ON lr.matched_found_item_id = fi.item_id;


-- 4. Checking item claims + records

SELECT
    ic.claim_id,
    fi.item_name,
    u.first_name,
    u.last_name,
    ic.claim_message,
    ic.status
FROM item_claims ic
JOIN found_items fi ON ic.item_id = fi.item_id JOIN users u ON ic.user_id = u.user_id;






-- Ensure proper housekeeping is done!
-- Checking for items that are found without proper records 

SELECT fi.item_id FROM found_items fi
LEFT JOIN categories c ON fi.category_id = c.category_id
LEFT JOIN locations l ON fi.location_id = l.location_id
LEFT JOIN users u ON fi.posted_by = u.user_id
WHERE c.category_id IS null OR l.location_id IS null OR u.user_id IS NULL;


-- Checking for lost reports without proper records 

SELECT lr.report_id FROM lost_reports lr
LEFT JOIN categories c ON lr.category_id = c.category_id
LEFT JOIN locations l ON lr.location_id = l.location_id
LEFT JOIN users u ON lr.submitted_by = u.user_id
WHERE c.category_id IS null OR u.user_id IS NULL;


-- Checking item claims without proper records 

SELECT ic.claim_id FROM item_claims ic
LEFT JOIN found_items fi ON ic.item_id = fi.item_id
LEFT JOIN users u ON ic.user_id = u.user_id
WHERE fi.item_id IS null OR u.user_id IS NULL;
