from flask import Flask, render_template, request, redirect, url_for, session, jsonify
import secrets
import pg8000.native
import getpass
from werkzeug.security import check_password_hash, generate_password_hash

app = Flask(
    __name__,
    template_folder="frontend",
    static_folder="frontend",
    static_url_path="/static"
)
app.secret_key = secrets.token_hex(32)
db_password = getpass.getpass("PostgreSQL password: ")

# Database connection
def get_db_connection():
    return pg8000.native.Connection(
        user='postgres',
        password=db_password,
        host='localhost',
        port=5432,
        database="campus_lost_found"
    )

@app.route('/')
def home():
    search = request.args.get('search', "").strip()
    item_type = request.args.get("type", "all") 
    conn = get_db_connection()

    try:
        items = conn.run("""
            SELECT 
                f.item_name,
                c.category_name,
                l.building_name,
                f.status
            FROM found_items f
            JOIN categories c 
                ON f.category_id = c.category_id
            JOIN locations l
                ON f.location_id = l.location_id
            WHERE (:item_type = 'all' OR :item_type = 'found')
                AND (
                    f.item_name ILIKE :search
                    OR c.category_name ILIKE :search
                    OR l.building_name ILIKE :search
                )
            UNION ALL
                         
            SELECT
                lr.item_name,
                c.category_name,
                l.building_name,
                lr.status
            FROM lost_reports lr
            JOIN categories c
                ON lr.category_id = c.category_id
            LEFT JOIN locations l
                ON lr.location_id = l.location_id
            WHERE (:item_type = 'all' OR :item_type = 'lost')
                AND (
                    lr.item_name ILIKE :search
                    OR c.category_name ILIKE :search
                    OR l.building_name ILIKE :search
                )
    """, search=f"%{search}%", item_type=item_type)

        return render_template(
            "index.html",
            items=items
        )
    
    finally:
        conn.close()
        
@app.route("/report", methods=["GET", "POST"])
def report():
    if not session.get("user_id"):
        return redirect(url_for("login"))
    

    if request.method == "POST":

        if not request.form["item_name"].strip():
            return "Item name is required", 400
        
        if len(request.form["item_name"]) > 70:
            return "Item name is too long.", 400
        conn = get_db_connection()

        try:
            if request.form["report_type"] == "found":
                conn.run("""
                    INSERT INTO found_items (
                        item_name, description,
                        category_id, location_id,
                        date_found, posted_by
                    )
                    VALUES (
                        :name, :description,
                        :category, :location,
                        :item_date, :user_id
                    )
                """,
                    name=request.form["item_name"],
                    description=request.form["description"],
                    category=int(request.form["category"]),
                    location=int(request.form["location"]),
                    item_date=request.form["item_date"],
                    user_id=session["user_id"]
                )
            elif request.form["report_type"] == "lost":
                conn.run("""
                    INSERT INTO lost_reports (
                        item_name, description,
                        category_id, location_id,
                        date_lost, submitted_by
                    )
                    VALUES (
                        :name, :description,
                        :category, :location,
                        :item_date, 1
                    )
                """,
                    name=request.form["item_name"],
                    description=request.form["description"],
                    category=int(request.form["category"]),
                    location=int(request.form["location"]),
                    item_date=request.form["item_date"]
                )
            else:
                return "Invalid report type", 400

            return redirect(url_for("home"))

        finally:
            conn.close()

    conn = get_db_connection()

    try:
        categories = conn.run("""
            SELECT category_id, category_name
            FROM categories
            ORDER BY category_name
        """)

        locations = conn.run("""
            SELECT location_id, building_name
            FROM locations
            ORDER BY building_name
        """)

        return render_template(
            "report.html",
            categories=categories,
            locations=locations
        )

    finally:
        conn.close()
@app.route("/login")
def login():
    return render_template("login.html")
@app.route("/api/login", methods=["POST"])
def api_login():
    data = request.get_json(silent=True) or {}
    email = data.get("email", "").strip().lower()
    password = data.get("password", "")

    conn = get_db_connection()

    try:
        user = conn.run("""
            SELECT user_id, password_hash, role_id
            FROM users
            WHERE email = :email
            AND active_status = TRUE
        """, email=email)

        if not user or not check_password_hash(user[0][1], password):
            return jsonify({"error": "Invalid credentials"}), 401

        session.clear()
        session["user_id"] = user[0][0]
        session["role_id"] = user[0][2]

        role = {
            1: "regular",
            2: "staff",
            3: "admin"
        }.get(user[0][2], "unknown")

        return jsonify({"success": True, "role": role})

    finally:
        conn.close()

@app.route("/logout", methods=["POST"])
def logout():
    session.clear()
    return redirect(url_for("home"))

@app.route("/dashboard")
def dashboard():
    if not session.get("user_id"):
        return redirect(url_for("login"))
    
    return render_template("regular.html")

@app.route("/api/me")
def api_me():
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    conn = get_db_connection()

    try:
        users = conn.run("""
            SELECT first_name, last_name, role_id
            FROM users
            WHERE user_id = :user_id
            AND active_status = TRUE
        """, user_id=session["user_id"])
        
        if not users:
            session.clear()
            return jsonify({"error": "Invalid user"}), 401
        
        return jsonify({
            "name": users[0][0] + " " + users[0][1],
            "role": {1: "regular", 2: "staff", 3: "admin"}.get(users[0][2], "unknown")
        })
    
    finally:
        conn.close()

@app.route("/api/items", methods=["GET", "POST"])
def api_items():
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    if request.method == "POST":
        return api_create_item()
    
    search = request.args.get("search", "").strip().lower()
    category = request.args.get("category", "").strip().lower()
    location = request.args.get("location", "").strip().lower()
    status = request.args.get("status", "").strip().lower()
    conn = get_db_connection()

    try:
        rows = conn.run("""
            SELECT f.item_id, f.item_name,
                    c.category_name, l.building_name,
                    f.date_found, f.description,
                    f.posted_by, 'found', f.status
            FROM found_items f
            JOIN categories c ON f.category_id = c.category_id
            JOIN locations l ON f.location_id = l.location_id
            
            UNION ALL
                        
            SELECT r.report_id, r.item_name,
                    c.category_name, l.building_name,
                    r.date_lost, r.description,
                    r.submitted_by, 'lost', r.status
            FROM lost_reports r
            JOIN categories c ON r.category_id = c.category_id
            JOIN locations l ON r.location_id = l.location_id
        """)

        return jsonify([
            {
                "id": str(row[7]) + "-" + str(row[0]),
                "name": row[1],
                "category": row[2],
                "location": row[3],
                "date": str(row[4]),
                "description": row[5],
                "isMine": row[6] == session["user_id"],
                "status": row[7],
                "canClaim": row[7] == "found"
                    and row[8] == "Currently Available"
                    and row[6] != session["user_id"]
            }
            for row in rows
            if (not search or search in row[1].lower())
            and (not category or category == row[2].lower())
            and (not location or location in row[3].lower())
            and (not status or status == row[7])
        ])
    
    finally:
        conn.close()

@app.route("/api/items/mine")
def api_my_items():
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    response = api_items()
    items = response.get_json()

    return jsonify([
        item for item in items if item["isMine"]
    ])

@app.route("/api/items/<item_id>", methods=["PATCH"])
def api_edit_item(item_id):
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    data = request.get_json(silent=True) or {}

    try:
        item_type, record_id = item_id.split("-", 1)
        record_id = int(record_id)
    
    except ValueError:
        return jsonify({"error": "Invalid item ID"}), 400
    
    if item_type not in ("found", "lost"):
        return jsonify({"error": "Invalid report type"}), 400
    
    if data.get("status") != item_type:
        return jsonify({"error": "Cannot change report type"}), 400
    
    conn = get_db_connection()

    try:
        categories = conn.run("""
            SELECT category_id FROM categories
            WHERE category_name = :category
        """, category=data.get("category"))

        locations = conn.run("""
            SELECT location_id FROM locations
            WHERE building_name = :location
        """, location=data.get("location"))

        if not categories or not locations:
            return jsonify({"error": "Invalid category or location"}), 400
        
        name = data.get("name", "").strip()

        if not name or len(name) > 70:
            return jsonify({"error": "Invalid item name"}), 400

        if item_type == "found":
            table = "found_items"
            id_column = "item_id"
            owner_column = "posted_by"
            date_column = "date_found"
        else:
            table = "lost_reports"
            id_column = "report_id"
            owner_column = "submitted_by"
            date_column = "date_lost"

        updated = conn.run(f"""
            UPDATE {table}
            SET item_name = :name,
                description = :description,
                category_id = :category,
                location_id = :location,
                {date_column} = :item_date
            WHERE {id_column} = :record_id
            AND {owner_column} = :user_id
            RETURNING {id_column}
        """,
            name=name,
            description=data.get("description", ""),
            category=categories[0][0],
            location=locations[0][0],
            item_date=data.get("date"),
            record_id=record_id,
            user_id=session["user_id"]
        )

        if not updated:
            return jsonify({"error": "Report not found or access denied"}), 404
        
        return jsonify({"success": True})
    
    finally:
        conn.close()

def api_create_item():
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    data = request.get_json(silent=True) or {}

    name = data.get("name", "").strip()
    item_type = data.get("status")

    if not name or len(name) > 70:
        return jsonify({"error": "Invalid item name"}), 400
    
    if item_type not in ("found", "lost"):
        return jsonify({"error": "Invalid report type"}), 400
    
    conn = get_db_connection()

    try:
        categories = conn.run("""
            SELECT category_id FROM categories
            WHERE category_name = :category
        """, category=data.get("category"))

        locations = conn.run("""
            SELECT location_id FROM locations
            WHERE building_name = :location
        """, location=data.get("location"))

        if not categories or not locations:
            return jsonify({"error": "Invalid category or location"}), 400
        
        if item_type == "found":
            table = "found_items"
            date_column = "date_found"
            owner_column = "posted_by"
        else:
            table = "lost_reports"
            date_column = "date_lost"
            owner_column = "submitted_by"

        conn.run(f"""
            INSERT INTO {table}
            (item_name, description, category_id,
            location_id, {date_column}, {owner_column})
            VALUES (:name, :description, :category,
                    :location, :item_date, :user_id)
        """,
            name=name,
            description=data.get("description", ""),
            category=categories[0][0],
            location=locations[0][0],
            item_date=data.get("date"),
            user_id=session["user_id"]
        )

        return jsonify({"success": True}), 201
    
    finally:
        conn.close()

@app.route("/api/items/<item_id>/claims", methods=["POST"])
def api_claim_item(item_id):
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401
    
    data = request.get_json(silent=True) or {}
    message = data.get("claim_message", "").strip()

    if not message:
        return jsonify({"error": "Claim message is required"}), 400
    
    try:
        item_type, record_id = item_id.split("-", 1)
        record_id = int(record_id)
    except ValueError:
        return jsonify({"error": "Invalid item ID"}), 400
    
    if item_type != "found":
        return jsonify({"error": "Only found items can be claimed"}), 400
    
    conn = get_db_connection()


    try:
        conn.run("BEGIN")

        items = conn.run("""
            SELECT posted_by, status
            FROM found_items
            WHERE item_id = :record_id
            FOR UPDATE
        """, record_id=record_id)

        if not items:
            return jsonify({"error": "Item not found"}), 404

        if items[0][0] == session["user_id"]:
            return jsonify({"error": "Cannot claim your own item"}), 400

        if items[0][1] != "Currently Available":
            return jsonify({"error": "Item is unavailable"}), 400

        existing = conn.run("""
            SELECT claim_id FROM item_claims
            WHERE item_id = :record_id
            AND user_id = :user_id
            AND status = 'Pending'
        """, record_id=record_id,
            user_id=session["user_id"])

        if existing:
            return jsonify({"error": "Claim already submitted"}), 400

        conn.run("""
            INSERT INTO item_claims
            (item_id, user_id, claim_message)
            VALUES (:record_id, :user_id, :message)
        """, record_id=record_id,
            user_id=session["user_id"],
            message=message)

        conn.run("""
            UPDATE found_items
            SET status = 'Claim Ongoing'
            WHERE item_id = :record_id
        """, record_id=record_id)

        conn.run("COMMIT")

        return jsonify({"success": True}), 201

    finally:
        try:
            conn.run("ROLLBACK")
        finally:
            conn.close()

@app.route("/staff")
def staff_dashboard():
    if not session.get("user_id"):
        return redirect(url_for("login"))
    
    if session.get("role_id") not in (2, 3):
        return "Access denied", 403
    
    return render_template("staff.html")

@app.route("/api/claims")
def api_claims():
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401

    if session.get("role_id") not in (2, 3):
        return jsonify({"error": "Access denied"}), 403

    conn = get_db_connection()

    try:
        rows = conn.run("""
            SELECT c.claim_id, f.item_name,
                   u.first_name, u.last_name,
                   c.claim_message, c.status
            FROM item_claims c
            JOIN found_items f ON c.item_id = f.item_id
            JOIN users u ON c.user_id = u.user_id
            ORDER BY c.claim_id DESC
        """)

        return jsonify([
            {
                "id": row[0],
                "item_name": row[1],
                "student": row[2] + " " + row[3],
                "message": row[4],
                "status": row[5]
            }
            for row in rows
        ])

    finally:
        conn.close()


@app.route("/api/claims/<int:claim_id>", methods=["PATCH"])
def api_review_claim(claim_id):
    if not session.get("user_id"):
        return jsonify({"error": "Not logged in"}), 401

    if session.get("role_id") not in (2, 3):
        return jsonify({"error": "Access denied"}), 403

    data = request.get_json(silent=True) or {}
    status = data.get("status")

    if status not in ("Approved", "Rejected"):
        return jsonify({"error": "Invalid status"}), 400

    conn = get_db_connection()

    try:
        conn.run("BEGIN")

        claims = conn.run("""
            SELECT item_id
            FROM item_claims
            WHERE claim_id = :claim_id
        """, claim_id=claim_id)

        if not claims:
            return jsonify({"error": "Claim not found"}), 404

        item_id = claims[0][0]

        conn.run("""
            SELECT item_id FROM found_items
            WHERE item_id = :item_id
            FOR UPDATE
        """, item_id=item_id)

        updated = conn.run("""
            UPDATE item_claims
            SET status = :status
            WHERE claim_id = :claim_id
            AND status = 'Pending'
            RETURNING claim_id
        """, status=status, claim_id=claim_id)

        if not updated:
            return jsonify({"error": "Claim already reviewed"}), 400

        remaining = conn.run("""
            SELECT claim_id FROM item_claims
            WHERE item_id = :item_id
            AND status IN ('Pending', 'Approved')
        """, item_id=item_id)

        item_status = "Claim Ongoing" if remaining else "Currently Available"

        conn.run("""
            UPDATE found_items
            SET status = :status
            WHERE item_id = :item_id
        """, status=item_status, item_id=item_id)

        conn.run("COMMIT")

        return jsonify({"success": True})

    finally:
        try:
            conn.run("ROLLBACK")
        finally:
            conn.close()
if __name__ == "__main__":
    app.run(debug=False)