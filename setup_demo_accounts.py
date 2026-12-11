import getpass
import pg8000.native
from werkzeug.security import generate_password_hash

conn = pg8000.native.Connection(
    user="postgres",
    password=getpass.getpass("PostgreSQL password: "),
    host="localhost",
    port=5432,
    database="campus_lost_found"
)

try:
    conn.run("""
        UPDATE users
        SET password_hash = :password
        WHERE email = 'alex.morgan@adelphi.edu'
    """, password=generate_password_hash("CampusTest123!"))

    conn.run("""
        INSERT INTO users
        (first_name, last_name, email, password_hash,
          role_id, active_status)
        SELECT 'Test', 'Moderator', 'moderator@example.com',
             :password, role_id, TRUE
        
        FROM roles
        WHERE role_id = 2
        ON CONFLICT (email) DO UPDATE
        SET password_hash = EXCLUDED.password_hash
    """, password=generate_password_hash("StaffTest123!"))

    print("Demo accounts configured successfully.")

finally:
    conn.close()