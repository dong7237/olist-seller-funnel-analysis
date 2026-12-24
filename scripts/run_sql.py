"""sql/ 폴더의 분석 쿼리를 순서대로 실행하고, SELECT 결과를 results/ 에 CSV로 저장한다.

사용법 (저장소 루트에서):
    mysql --local-infile=1 < sql/01_schema_and_load.sql   # 최초 1회 적재
    python scripts/run_sql.py

접속 정보는 환경변수로 바꿀 수 있다: MYSQL_HOST, MYSQL_PORT, MYSQL_USER, MYSQL_PASSWORD, MYSQL_SOCKET
"""
import csv
import os
import re
from pathlib import Path

import pymysql

ROOT = Path(__file__).resolve().parents[1]
SQL_DIR, OUT_DIR = ROOT / "sql", ROOT / "results"


def connect():
    kw = dict(user=os.getenv("MYSQL_USER", "root"), password=os.getenv("MYSQL_PASSWORD", ""),
              database="olist_funnel", charset="utf8mb4")
    if os.getenv("MYSQL_HOST"):
        kw.update(host=os.environ["MYSQL_HOST"], port=int(os.getenv("MYSQL_PORT", "3306")))
    else:
        kw.update(unix_socket=os.getenv("MYSQL_SOCKET", "/run/mysqld/mysqld.sock"))
    return pymysql.connect(**kw)


def statements(text):
    text = re.sub(r"--[^\n]*", "", text)          # 주석 제거
    for stmt in text.split(";"):
        stmt = stmt.strip()
        if stmt and not stmt.upper().startswith("USE "):
            yield stmt


def main():
    OUT_DIR.mkdir(exist_ok=True)
    conn = connect()
    for path in sorted(p for p in SQL_DIR.glob("*.sql") if not p.name.startswith("01_")):
        selects = [s for s in statements(path.read_text(encoding="utf-8")) if s.upper().startswith(("SELECT", "WITH"))]
        for i, stmt in enumerate(selects, 1):
            with conn.cursor() as cur:
                cur.execute(stmt)
                cols = [c[0] for c in cur.description]
                rows = cur.fetchall()
            name = path.stem if len(selects) == 1 else f"{path.stem}_{i}"
            with open(OUT_DIR / f"{name}.csv", "w", newline="", encoding="utf-8-sig") as f:
                w = csv.writer(f)
                w.writerow(cols)
                w.writerows(rows)
            print(f"{name}.csv  ({len(rows)} rows)")
    conn.close()


if __name__ == "__main__":
    main()
