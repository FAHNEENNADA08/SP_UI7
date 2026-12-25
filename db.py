import os
import pymysql
from pymysql.cursors import DictCursor
from contextlib import contextmanager
from config import Config


def get_connection(include_db: bool = True):
    kwargs = dict(
        host=Config.MYSQL_HOST,
        port=Config.MYSQL_PORT,
        user=Config.MYSQL_USER,
        password=Config.MYSQL_PASSWORD,
        charset="utf8mb4",
        cursorclass=DictCursor,
        autocommit=False,
    )
    if include_db:
        kwargs["database"] = Config.MYSQL_DATABASE
    return pymysql.connect(**kwargs)


@contextmanager
def db_session():
    conn = get_connection(include_db=True)
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


def ensure_database_and_schema():
    conn = get_connection(include_db=False)
    try:
        with conn.cursor() as cur:
            cur.execute(
                f"CREATE DATABASE IF NOT EXISTS `{Config.MYSQL_DATABASE}` "
                "CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
            )
        conn.commit()
    finally:
        conn.close()

    schema_path = os.path.join(Config.BASE_DIR, "schema.sql")
    with open(schema_path, "r", encoding="utf-8") as f:
        sql_text = f.read()

    # Strip SQL comments and execute statement-by-statement
    lines = [ln for ln in sql_text.splitlines() if not ln.strip().startswith("--")]
    statements = [s.strip() for s in "\n".join(lines).split(";") if s.strip()]

    with db_session() as conn:
        with conn.cursor() as cur:
            for stmt in statements:
                cur.execute(stmt)
