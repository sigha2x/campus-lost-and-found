-- Creates the indexes needed to improve searching performance (especially when theres hundreds to thousands of records)


-- Simple check to verify if user is in the correct database [campus_lost_and_found]
select current_database(), current_schema(), current_user;

-- USERS (Only one needed)
CREATE INDEX IF NOT EXISTS index_users_role_id ON users(role_id);


-- FOUND ITEMS (5 needed)
CREATE INDEX IF NOT EXISTS index_found_items_category ON found_items(category_id);

CREATE INDEX IF NOT EXISTS index_found_items_location ON found_items(location_id);


CREATE INDEX IF NOT EXISTS index_found_items_posted_by ON found_items(posted_by);


CREATE INDEX IF NOT EXISTS index_found_items_status ON found_items(status);

CREATE INDEX IF NOT EXISTS index_found_items_date_found ON found_items(date_found);


-- LOST REPORTS (Again 5 needed)
CREATE INDEX IF NOT EXISTS index_lost_reports_category ON lost_reports(category_id);
CREATE INDEX IF NOT EXISTS index_lost_reports_location ON lost_reports(location_id);
CREATE INDEX IF NOT EXISTS index_lost_reports_submitted_by ON lost_reports(submitted_by);
CREATE INDEX IF NOT EXISTS index_lost_reports_status ON lost_reports(status);
CREATE INDEX IF NOT EXISTS index_lost_reports_date_lost ON lost_reports(date_lost);


-- ITEM CLAIMS (Only 3 are needed)
CREATE INDEX IF NOT EXISTS index_item_claims_item ON item_claims(item_id);
CREATE INDEX IF NOT EXISTS index_item_claims_user ON item_claims(user_id);
CREATE INDEX IF NOT EXISTS index_item_claims_status ON item_claims(status);
