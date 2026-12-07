-- Necessary starting Data for the DB (inserts)




-- 1. ROLES
INSERT INTO roles (role_name, description) VALUES
('Student', 'Can submit any lost reports, post any found items, and submit claims.'),
('Moderator', 'Are able to review reports, manage and handle found items, and process potential claims.'),
('Administrator', 'Highest level role; are able to manage users, roles, and any system-wide settings.');


-- 2. CATEGORIES
INSERT INTO categories (category_name, description) VALUES
('Accessories', 'Bags, wallets, rings, keys, jewellery, bottles, glasses and other personal accessories.'),
('Books', 'Articles, textbooks, novels, and other reading materials including coursework from classes.'),
('Clothing', 'Beanies, jackets, sweaters, shirts, other hats, and various other articles of clothing.'),
('Documents', 'ID cards, student IDs, building passes and permits, and paperwork.'),
('Technology', 'Phones, laptops, headphones, chargers, smart watches and many other electronically powered devices.'),
('School Supplies', 'Erasers, pens, pencils, instruments of measurement, calculators, folders, and other kinds of stationery.'),
('Other', 'Items that do not fit into the all of the other categories.');


-- 3. ALL ADELPHI CAMPUS BULDING LOCATIONS (GARDEN CITY)
INSERT INTO locations (building_name, area_details)
VALUES
('Angello Alumni House', NULL),
('Alumnae Hall', NULL),
('Blodgett Hall', NULL),
('Chapman Hall', NULL),
('Center for Recreation and Sport', NULL),
('Eddy Hall', NULL),
('Earle Hall A', NULL),
('Earle Hall B', NULL),
('Early Learning Center', NULL),
('Grounds Maintenance Building', NULL),
('Hagedorn Hall of Enterprise', NULL),
('Harvey Hall', NULL),
('Hy Weinberg Center', NULL),
('Adele and Herbert J. Klapper Center for Fine Arts', NULL),
('Linen Hall', NULL),
('Levermore Hall', NULL),
('Nexus', NULL),
('Performing Arts Center', NULL),
('Parking Garage', NULL),
('Post Hall', NULL),
('Post Hall Annex', NULL),
('Residence Hall A', NULL),
('Residence Hall B', NULL),
('Science Building', NULL),
('Social Work Building', NULL),
('Swirbul Library', NULL),
('Ruth S. Harley University Center', NULL),
('Woodruff Hall', NULL),
('Waldo Hall', NULL);

SELECT
    current_database(),
    current_schema(),
    current_user,
    to_regclass('public.roles');
