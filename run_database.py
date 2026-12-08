"""
Campus Lost and Found - database runner.

Connects to PostgreSQL from Python and runs every SQL file in the sql/
folder in the right order:

    1. setup.sql               -> creates the campus_lost_found database
    2. createTables.sql        -> creates the 7 tables
    3. createIndexes.sql       -> creates the search indexes
    4. insertData.sql          -> roles, categories, campus buildings
    5. sampleData.sql          -> demo users, found items, lost reports, claims
    6. verification.sql        -> checks the tables and lookup data
    7. verifyRelationships.sql -> checks the foreign keys join correctly
    8. viewTables.sql          -> prints every table
    9. appQueries.sql          -> the queries the app will use

Usage (from this folder):
    python -m pip install -r requirements.txt
    python run_database.py                 # build (if needed) + run all checks
    python run_database.py --reset         # drop the database and rebuild it
    python run_database.py --password XYZ  # or set the PGPASSWORD variable

Connection settings can also come from the environment variables
PGHOST, PGPORT, PGUSER, PGPASSWORD.
"""

import argparse
import getpass
import os
import re
import sys
from pathlib import Path

import pg8000.native

SQL_DIR = Path(__file__).resolve().parent / "sql"

# Files that build the database, in the order they must run.
BUILD_FILES = [
    "createTables.sql",
    "createIndexes.sql",
    "insertData.sql",
    "sampleData.sql",
]

# Files that only read/check the data, in the order they run.
CHECK_FILES = [
    "verification.sql",
    "verifyRelationships.sql",
    "viewTables.sql",
    "appQueries.sql",
]


# ---------------------------------------------------------------- SQL helpers

def split_sql(text):
    """Split a .sql file into single statements.

    Handles -- comments, /* */ comments and 'quoted strings' so a ; inside
    a string or comment does not end a statement.
    """
    statements, current = [], []
    i, n = 0, len(text)
    while i < n:
        ch = text[i]
        if text.startswith("--", i):                      # line comment
            end = text.find("\n", i)
            i = n if end == -1 else end + 1
            current.append("\n")
            continue
        if text.startswith("/*", i):                      # block comment
            end = text.find("*/", i + 2)
            i = n if end == -1 else end + 2
            current.append(" ")
            continue
        if ch == "'":                                      # string literal
            j = i + 1
            while j < n:
                if text[j] == "'" and j + 1 < n and text[j + 1] == "'":
                    j += 2                                 # escaped ''
                elif text[j] == "'":
                    break
                else:
                    j += 1
            current.append(text[i:j + 1])
            i = j + 1
            continue
        if ch == ";":
            stmt = "".join(current).strip()
            if stmt:
                statements.append(stmt)
            current = []
            i += 1
            continue
        current.append(ch)
        i += 1
    stmt = "".join(current).strip()
    if stmt:
        statements.append(stmt)
    return statements


def read_sql(name):
    path = SQL_DIR / name
    if not path.exists():
        sys.exit(f"Missing file: {path}")
    return split_sql(path.read_text(encoding="utf-8"))


def short(stmt, width=70):
    one_line = " ".join(stmt.split())
    return one_line if len(one_line) <= width else one_line[: width - 3] + "..."


def print_table(columns, rows, max_rows=40, max_width=40):
    """Print query results as a simple text table."""
    if not columns:
        return
    def cell(v):
        s = "NULL" if v is None else str(v)
        return s if len(s) <= max_width else s[: max_width - 3] + "..."
    shown = [[cell(v) for v in row] for row in rows[:max_rows]]
    widths = [len(c) for c in columns]
    for row in shown:
        widths = [max(w, len(v)) for w, v in zip(widths, row)]
    line = "  +-" + "-+-".join("-" * w for w in widths) + "-+"
    print(line)
    print("  | " + " | ".join(c.ljust(w) for c, w in zip(columns, widths)) + " |")
    print(line)
    for row in shown:
        print("  | " + " | ".join(v.ljust(w) for v, w in zip(row, widths)) + " |")
    print(line)
    extra = len(rows) - len(shown)
    print(f"  ({len(rows)} row{'s' if len(rows) != 1 else ''}"
          + (f", {extra} not shown" if extra > 0 else "") + ")")


def run_file(conn, name, show_results):
    """Run every statement in one .sql file. Returns the number of errors."""
    statements = read_sql(name)
    print(f"\n=== {name}  ({len(statements)} statements) ===")
    errors = 0
    for number, stmt in enumerate(statements, 1):
        try:
            rows = conn.run(stmt)
            columns = [c["name"] for c in (conn.columns or [])]
            if show_results and columns:
                print(f"\n  [{number}] {short(stmt)}")
                print_table(columns, rows or [])
            else:
                print(f"  OK  [{number}] {short(stmt)}")
        except pg8000.native.DatabaseError as exc:
            errors += 1
            info = exc.args[0] if exc.args and isinstance(exc.args[0], dict) else {}
            message = info.get("M", str(exc))
            print(f"  ERROR [{number}] {short(stmt)}\n        -> {message}")
    return errors


# ------------------------------------------------------------ database setup

def database_name_from_setup():
    """Read the database name from setup.sql (CREATE DATABASE <name>)."""
    text = (SQL_DIR / "setup.sql").read_text(encoding="utf-8")
    match = re.search(r"CREATE\s+DATABASE\s+\"?(\w+)\"?", text, re.IGNORECASE)
    if not match:
        sys.exit("Could not find 'CREATE DATABASE <name>' in setup.sql")
    return match.group(1)


def connect(args, database):
    return pg8000.native.Connection(
        user=args.user, password=args.password, host=args.host,
        port=args.port, database=database,
    )


def ensure_database(args, db_name):
    """Run setup.sql against the default 'postgres' database if needed."""
    print(f"Connecting to PostgreSQL at {args.host}:{args.port} as {args.user} ...")
    admin = connect(args, "postgres")
    try:
        exists = admin.run("SELECT 1 FROM pg_database WHERE datname = :d", d=db_name)
        if exists and args.reset:
            print(f"--reset: dropping database {db_name}")
            admin.run(f'DROP DATABASE "{db_name}" WITH (FORCE)')
            exists = []
        if exists:
            print(f"Database {db_name} already exists, skipping setup.sql")
        else:
            print(f"\n=== setup.sql ===")
            for stmt in read_sql("setup.sql"):
                admin.run(stmt)
                print(f"  OK  {short(stmt)}")
    finally:
        admin.close()


def tables_exist(conn):
    return bool(conn.run("SELECT to_regclass('public.roles')")[0][0])


# ---------------------------------------------------------------------- main

def main():
    parser = argparse.ArgumentParser(description="Build and check the Campus Lost and Found database.")
    parser.add_argument("--host", default=os.environ.get("PGHOST", "localhost"))
    parser.add_argument("--port", type=int, default=int(os.environ.get("PGPORT", 5432)))
    parser.add_argument("--user", default=os.environ.get("PGUSER", "postgres"))
    parser.add_argument("--password", default=os.environ.get("PGPASSWORD"))
    parser.add_argument("--reset", action="store_true", help="drop the database and build it again")
    parser.add_argument("--build-only", action="store_true", help="build the database, skip the check files")
    args = parser.parse_args()

    if args.password is None:
        args.password = getpass.getpass(f"PostgreSQL password for {args.user}: ")

    db_name = database_name_from_setup()
    try:
        ensure_database(args, db_name)
        conn = connect(args, db_name)
    except pg8000.native.InterfaceError as exc:
        sys.exit(f"\nCould not connect to PostgreSQL: {exc}\n"
                 "Is PostgreSQL installed and running, and are host/port/user/password right?")
    except pg8000.native.DatabaseError as exc:
        sys.exit(f"\nPostgreSQL refused the connection: {exc}")

    errors = 0
    try:
        if tables_exist(conn):
            print(f"\nTables already exist in {db_name}, skipping the build files "
                  "(use --reset to rebuild).")
        else:
            for name in BUILD_FILES:
                errors += run_file(conn, name, show_results=False)

        if not args.build_only:
            for name in CHECK_FILES:
                errors += run_file(conn, name, show_results=True)
    finally:
        conn.close()

    print("\n" + "=" * 60)
    if errors:
        print(f"Finished with {errors} error(s). See the ERROR lines above.")
        sys.exit(1)
    print(f"All SQL files ran successfully on database {db_name}.")


if __name__ == "__main__":
    main()
