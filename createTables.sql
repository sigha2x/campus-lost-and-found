-- All tables necessary for this database to be initially set up


-- Quick simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;



-- 1. ROLES
CREATE TABLE roles (role_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, role_name VARCHAR(50) NOT NULL UNIQUE, description TEXT);


-- 2. USERS
CREATE TABLE users (
    user_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    
    first_name VARCHAR(30) NOT NULL, last_name VARCHAR(30) NOT NULL, email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role_id INTEGER NOT NULL,
    active_status BOOLEAN NOT NULL DEFAULT TRUE, 
    last_login TIMESTAMP,

    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);


-- 3. CATEGORIES
CREATE TABLE categories (category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, category_name VARCHAR(100) NOT NULL UNIQUE, description TEXT);


-- 4. LOCATIONS
CREATE TABLE locations (location_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, building_name VARCHAR(100) NOT NULL, area_details TEXT);


-- 5. FOUND ITEMS
CREATE TABLE found_items (
    item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, item_name VARCHAR(70) NOT NULL, description TEXT,
    category_id INTEGER NOT NULL, location_id INTEGER NOT NULL,
    date_found DATE NOT NULL, date_posted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    posted_by INTEGER NOT NULL,
    image_url TEXT,
    status VARCHAR(40) NOT NULL DEFAULT 'Currently Available',

    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (location_id) REFERENCES locations(location_id),
    FOREIGN KEY (posted_by) REFERENCES users(user_id),

    CHECK (status IN ('Currently Available', 'Claim Ongoing', 'Claimed', 'Solved'))
);


-- 6. LOST REPORTS
CREATE TABLE lost_reports (
    report_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, item_name VARCHAR(70) NOT NULL, description TEXT,
    category_id INTEGER NOT NULL, location_id INTEGER,
    date_lost DATE NOT NULL, date_submitted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    submitted_by INTEGER NOT NULL, matched_found_item_id INTEGER,
    status VARCHAR(30) NOT NULL DEFAULT 'Active',

    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (location_id) REFERENCES locations(location_id),
    FOREIGN KEY (submitted_by) REFERENCES users(user_id),
    FOREIGN KEY (matched_found_item_id) REFERENCES found_items(item_id),

    CHECK (status IN ('Active', 'Matched', 'Solved', 'Closed'))
);




-- 7. ITEM CLAIMS
CREATE TABLE item_claims (
    claim_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    item_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    claim_message TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'Pending',
    date_submitted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (item_id) REFERENCES found_items(item_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),

    CHECK (status IN ('Pending', 'Approved', 'Rejected'))
);



