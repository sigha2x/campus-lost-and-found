

-- IMPORTANT TO NOTE:
-- Under no circumstances are these real student email addresses and passwords. These are ONLY demonstration accounts. 
-- I, Prabhjot Singh do not take responsibility and all names provided are purely coincidental. The password_hash values are absolutely NOT real hashes.

-- The following scripts are merely sample data not to be taken literally:


-- Simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;


-- Sample data for the users table (student info etc)

INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Alex', 'Morgan', 'alex.morgan@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;


INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Jordan', 'Lee', 'jordan.lee@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;


INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Taylor', 'Patel', 'taylor.patel@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;


INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Kanye', 'East', 'kanye.east@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;


INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Victoria', 'Kaur', 'victoria.kaur@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;


INSERT INTO users (first_name, last_name, email, password_hash, role_id)
SELECT 'Prabhjot', 'Singh', 'prabhjot.singh@adelphi.edu', 'SAMPLE_ONLY_NOT_A_VALID_PASSWORD_HASH', role_id
FROM roles WHERE role_name = 'Student'
ON CONFLICT (email) DO NOTHING;



-- Sample data to be inserted to the found items table (random items)

INSERT INTO found_items (item_name, description, category_id, location_id, date_found, posted_by, status) SELECT
    'Black iPhone 15',
    'Black iPhone found near the library.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 1,
    u.user_id,
    'Currently Available'
FROM categories c, locations l, users u
WHERE c.category_name = 'Technology'
  AND l.building_name = 'Swirbul Library'
  AND u.email = 'alex.morgan@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM found_items fi
      WHERE fi.item_name = 'Black iPhone 15'
        AND fi.posted_by = u.user_id
  );


INSERT INTO found_items
    (item_name, description, category_id, location_id, date_found, posted_by, status) SELECT
    'Blue North Face Jacket',
    'Blue jacket left behind in the university center.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 2,
    u.user_id,
    'Currently Available'
FROM categories c, locations l, users u
WHERE c.category_name = 'Clothing'
  AND l.building_name = 'Ruth S. Harley University Center'
  AND u.email = 'jordan.lee@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM found_items fi
      WHERE fi.item_name = 'Blue North Face Jacket'
        AND fi.posted_by = u.user_id
  );

INSERT INTO found_items
    (item_name, description, category_id, location_id, date_found, posted_by, status) SELECT
    'Black Water Bottle',
    'Black bottle with the name, Prabhjot attached to it. Come get your bottle.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 2,
    u.user_id,
    'Currently Available'
FROM categories c, locations l, users u
WHERE c.category_name = 'Other'
  AND l.building_name = 'Science Building'
  AND u.email = 'prabhjot.singh@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM found_items fi
      WHERE fi.item_name = 'Black Water Bottle'
        AND fi.posted_by = u.user_id
  );


INSERT INTO found_items
    (item_name, description, category_id, location_id, date_found, posted_by, status) SELECT
    'Crime and Punishment',
    'Drenched novel found in the Nexus Building.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 2,
    u.user_id,
    'Currently Available'
FROM categories c, locations l, users u
WHERE c.category_name = 'Books'
  AND l.building_name = 'Nexus'
  AND u.email = 'victoria.kaur@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM found_items fi
      WHERE fi.item_name = 'Crime and Punishment'
        AND fi.posted_by = u.user_id
  );

INSERT INTO found_items (item_name, description, category_id, location_id, date_found, posted_by, status)
SELECT
    'TI-84 Calculator',
    'Graphing calculator left behind in a classroom.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 1,
    u.user_id,
    'Currently Available'
FROM categories c, locations l, users u
WHERE c.category_name = 'Technology'
  AND l.building_name = 'Science Building'
  AND u.email = 'taylor.patel@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM found_items fi
      WHERE fi.item_name = 'TI-84 Calculator'
        AND fi.posted_by = u.user_id
  );




-- Sample lost reports of user postings

INSERT INTO lost_reports (item_name, description, category_id, location_id, date_lost, submitted_by, status) SELECT
    'Lost Black iPhone 15',
    'Looking for a black iPhone 15 that went missing.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 1,
    u.user_id,
    'Active'
FROM categories c, locations l, users u
WHERE c.category_name = 'Technology'
  AND l.building_name = 'Swirbul Library'
  AND u.email = 'jordan.lee@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM lost_reports lr
      WHERE lr.item_name = 'Lost Black iPhone 15'
        AND lr.submitted_by = u.user_id
  );


INSERT INTO lost_reports (item_name, description, category_id, location_id, date_lost, submitted_by, status) SELECT
    'Lost Blue Backpack',
    'Blue backpack containing school supplies.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 2,
    u.user_id,
    'Active'
FROM categories c, locations l, users u
WHERE c.category_name = 'Accessories'
  AND l.building_name = 'Levermore Hall'
  AND u.email = 'kanye.east@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM lost_reports lr
      WHERE lr.item_name = 'Lost Blue Backpack'
        AND lr.submitted_by = u.user_id
  );


INSERT INTO lost_reports (item_name, description, category_id, location_id, date_lost, submitted_by, status) SELECT
    'Lost TI-84 Calculator',
    'Looking for a missing TI-84 calculator.',
    c.category_id,
    l.location_id,
    CURRENT_DATE - 1,
    u.user_id,
    'Active'
FROM categories c, locations l, users u
WHERE c.category_name = 'School Supplies'
  AND l.building_name = 'Blodgett Hall'
  AND u.email = 'victoria.kaur@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM lost_reports lr
      WHERE lr.item_name = 'Lost TI-84 Calculator'
        AND lr.submitted_by = u.user_id
  );






-- Sample data for item claiming

INSERT INTO item_claims (item_id, user_id, claim_message, status) SELECT
    fi.item_id,
    u.user_id,
    'I believe this phone belongs to me. I can provide details to verify ownership.',
    'Pending'
FROM found_items fi, users u
WHERE fi.item_name = 'Black iPhone 15'
  AND u.email = 'jordan.lee@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM item_claims ic
      WHERE ic.item_id = fi.item_id
        AND ic.user_id = u.user_id
  );


INSERT INTO item_claims (item_id, user_id, claim_message, status) SELECT
    fi.item_id,
    u.user_id,
    'This calculator belongs to me. I can identify its distinguishing features.',
    'Pending'
FROM found_items fi, users u
WHERE fi.item_name = 'TI-84 Calculator'
  AND u.email = 'victoria.kaur@adelphi.edu'
  AND NOT EXISTS (
      SELECT 1 FROM item_claims ic
      WHERE ic.item_id = fi.item_id
        AND ic.user_id = u.user_id
  );

