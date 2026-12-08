"""Build the library database and print the result of every query in queries.sql."""
import sqlite3
from pathlib import Path

BASE = Path(__file__).parent


def main():
    con = sqlite3.connect(BASE / "library.db")
    for name in ("schema.sql", "seed.sql"):
        con.executescript((BASE / name).read_text(encoding="utf-8"))

    queries = [q.strip() for q in (BASE / "queries.sql").read_text(encoding="utf-8").split(";")]
    for query in queries:
        if "SELECT" not in query:
            continue
        title = next((l[3:] for l in query.splitlines() if l.startswith("-- ") and l[3].isdigit()), "Query")
        cur = con.execute(query)
        headers = [d[0] for d in cur.description]
        print(f"\n=== {title} ===")
        print(" | ".join(headers))
        for row in cur.fetchall():
            print(" | ".join(str(v) for v in row))

    con.close()


if __name__ == "__main__":
    main()
