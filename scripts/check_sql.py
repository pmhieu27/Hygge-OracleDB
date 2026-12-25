"""Check repository structure and SQL script boundaries without executing Oracle."""
from collections import Counter
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]


def check():
    errors = []
    files = sorted((ROOT / "sql").rglob("*.sql"))
    sql = {p: p.read_text(encoding="utf-8") for p in files}
    for path, text in sql.items():
        for target in re.findall(r"^@@(.+)$", text, re.M):
            if not (path.parent / target.strip()).is_file():
                errors.append(f"{path.name}: missing include {target}")
        if re.search(r'IDENTIFIED BY "a"', text, re.I):
            errors.append(f"{path.name}: original hardcoded password")
        if "chạy xong index===" in text:
            errors.append(f"{path.name}: unconverted prose")
        if path.parent.name == "schema" and re.search(r"^/\s*$", text, re.M):
            errors.append(f"{path.name}: SQL slash can execute a statement twice")
        if path.parent.name == "triggers":
            triggers = len(re.findall(r"CREATE OR REPLACE TRIGGER", text, re.I))
            terminators = len(re.findall(r"^/\s*$", text, re.M))
            if triggers != terminators:
                errors.append(f"{path.name}: missing PL/SQL terminator")
    all_sql = "\n".join(sql.values())
    for kind, expected in [("TABLE", 17), ("SEQUENCE", 10), ("OR REPLACE TRIGGER", 10)]:
        count = len(re.findall(rf"^CREATE {kind}\s+", all_sql, re.M | re.I))
        if count != expected:
            errors.append(f"{kind}: expected {expected}, found {count}")
    actual = Counter(m.upper() for p, text in sql.items() if p.parent.name == "data"
                     for m in re.findall(r"INSERT INTO\s+(\w+\.\w+)", text, re.I))
    counts_doc = (ROOT / "docs/seed-counts.md").read_text(encoding="utf-8")
    expected = {table: int(count) for table, count in
                re.findall(r"\| `(\w+\.\w+)` \| (\d+) \|", counts_doc)}
    if actual != expected:
        errors.append(f"seed counts differ: {dict(actual)}")
    install = (ROOT / "sql/install.sql").read_text(encoding="utf-8")
    if "examples/" in install or "data/" in install:
        errors.append("install must not run seed or concurrency examples")
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"PASS: {len(files)} SQL files, 17 tables, 10 sequences, 10 triggers, "
          f"{sum(actual.values())} seed inserts; includes and terminators checked.")


if __name__ == "__main__":
    check()
