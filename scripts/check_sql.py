"""Check repository structure and SQL script boundaries without executing Oracle."""
from collections import Counter
from pathlib import Path
import re

from format_sql import TABLE, format_sql

ROOT = Path(__file__).resolve().parents[1]


def check():
    errors = []
    files = sorted(p for folder in ('sql', 'backup/sql', 'examples')
                   for p in (ROOT / folder).rglob('*.sql'))
    sql = {p: p.read_text(encoding="utf-8") for p in files}
    for path, text in sql.items():
        if '"""' in text:
            errors.append(f'{path.name}: triple quotes are not SQL comments')
        if format_sql(path, text) != text:
            errors.append(f'{path.name}: formatting differs; run scripts/format_sql.py')
        # Ignore string contents and comments before checking delimiter balance.
        lexical = re.sub(r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"|--[^\n]*", '', text)
        balance = 0
        for char in lexical:
            if char == '(':
                balance += 1
            elif char == ')':
                balance -= 1
            if balance < 0:
                break
        if balance or "'" in lexical or '"' in lexical:
            errors.append(f'{path.name}: unmatched parentheses or quotes')
        for target in re.findall(r"^@@(.+)$", text, re.M):
            if not (path.parent / target.strip()).is_file():
                errors.append(f"{path.name}: missing include {target}")
        if re.search(r'IDENTIFIED BY "a"', text, re.I):
            errors.append(f"{path.name}: original hardcoded password")
        if "chạy xong index===" in text:
            errors.append(f"{path.name}: unconverted prose")
        if path.parent.name == "schema" and re.search(r"^/\s*$", text, re.M):
            errors.append(f"{path.name}: SQL slash can execute a statement twice")
        if path.parent.name in ('triggers', 'business_triggers', 'functions', 'procedures'):
            triggers = len(re.findall(r"CREATE OR REPLACE (?:TRIGGER|FUNCTION|PROCEDURE)", text, re.I))
            terminators = len(re.findall(r"^/\s*$", text, re.M))
            if triggers != terminators:
                errors.append(f"{path.name}: missing PL/SQL terminator")
    all_sql = "\n".join(sql.values())
    for kind, expected in [("TABLE", 17), ("SEQUENCE", 10), ("OR REPLACE TRIGGER", 12),
                           ('OR REPLACE FUNCTION', 2), ('OR REPLACE PROCEDURE', 8)]:
        count = len(re.findall(rf"^CREATE {kind}\s+", all_sql, re.M | re.I))
        if count != expected:
            errors.append(f"{kind}: expected {expected}, found {count}")
    actual = Counter(m.upper() for p, text in sql.items() if p.parent.name == "data"
                     for m in re.findall(r"INSERT INTO\s+(\w+\.\w+)", text, re.I))
    verification = (ROOT / 'sql/verify.sql').read_text(encoding='utf-8')
    expected = {table: int(count) for table, count in re.findall(
        r'SELECT COUNT\(\*\) INTO V_COUNT FROM (\w+\.\w+);\s*IF V_COUNT <> (\d+)', verification)}
    if actual != expected:
        errors.append(f"seed counts differ: {dict(actual)}")
    install = (ROOT / "sql/install.sql").read_text(encoding="utf-8")
    if "examples/" in install or "data/" in install:
        errors.append("install must not run seed or concurrency examples")
    if re.search(r'^ACCEPT\b', all_sql, re.M):
        errors.append('Installation inputs must come from .env, not ACCEPT prompts')
    tables = {}
    for match in TABLE.finditer(all_sql):
        columns = [line.strip().split()[0] for line in match[2].splitlines()]
        if len(columns) != len(set(columns)):
            errors.append(f'{match[1]}: duplicate columns')
        tables[match[1]] = set(columns)
    for table, column_list in re.findall(r'REFERENCES\s+(\w+\.\w+)\s*\(([^)]+)\)', all_sql):
        if table not in tables or not set(map(str.strip, column_list.split(','))) <= tables[table]:
            errors.append(f'Unknown referenced table/columns: {table}')
    for table, column in re.findall(r'(USER_\w+\.\w+)\.(\w+)%TYPE', all_sql):
        if table not in tables or column not in tables[table]:
            errors.append(f'Unknown anchored type: {table}.{column}%TYPE')
    created_spaces = set(re.findall(r'CREATE TABLESPACE (\w+)', all_sql))
    used_spaces = set(re.findall(r'(?:DEFAULT TABLESPACE|INDEX TABLESPACE|QUOTA UNLIMITED ON) "?(TBS_\w+)', all_sql))
    if not used_spaces <= created_spaces:
        errors.append(f'Undefined tablespaces: {used_spaces - created_spaces}')
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"PASS: {len(files)} SQL files, 17 tables, 10 sequences, 12 triggers, 2 functions, 8 procedures, "
          f"{sum(actual.values())} seed inserts; static structure and formatting checked. "
          'Oracle compilation still requires a test database.')


if __name__ == "__main__":
    check()
