"""Deterministic formatting for this project's Oracle scripts (no SQL execution)."""
from pathlib import Path
import argparse
import re

ROOT = Path(__file__).resolve().parents[1]
LEX = re.compile(r"'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"|--[^\n]*|/\*.*?\*/|[^'\"/-]+|.", re.S)
TABLE = re.compile(r"CREATE TABLE ([\w.]+)\s*\(\n(.*?)\n\);", re.S)


def code_case(text):
    # Preserve all literal contents, comments, substitution names and client paths.
    lines = []
    for line in text.splitlines():
        if line.lstrip().startswith(('@@', '@', 'PROMPT ', 'UNDEFINE ', 'DEFINE ')):
            lines.append(line.rstrip())
            continue
        pieces = []
        for match in LEX.finditer(line):
            part = match.group()
            if part.startswith(("'", '"', '--', '/*')):
                pieces.append(part)
            else:
                pieces.append(part.upper())
        lines.append(''.join(pieces).rstrip())
    return '\n'.join(lines)


def format_table(match):
    columns = []
    for line in match[2].splitlines():
        col = re.fullmatch(r'\s*(\w+)\s+(VARCHAR2\(\d+\)|CHAR\(\d+\)|NUMBER(?:\(\d+(?:,\s*\d+)?\))?|DATE)(\s+NOT NULL)?\s*(,?)\s*', line)
        if not col:
            raise ValueError(f'Unsupported column layout in {match[1]}')
        name, dtype, required, comma = col.groups()
        dtype = re.sub(r',\s*', ',', dtype)
        columns.append(f'    {name:<24}' + (f'{dtype:<16}NOT NULL' if required else dtype) + comma)
    return f'CREATE TABLE {match[1]} (\n' + '\n'.join(x.rstrip() for x in columns) + '\n);'


def format_sql(path, text):
    # Convert decorative triple-quoted headings into valid SQL comments.
    text = re.sub(r'^\s*"""[- ]*(.*?)[- ]*"""\s*$', r'-- \1', text, flags=re.M)
    text = code_case(text.replace('\t', '    '))
    # Normalize decorative comments without removing their descriptions.
    lines = []
    for line in text.splitlines():
        if re.fullmatch(r'-- ={12,}', line):
            lines.append(line)
        elif line.lstrip().startswith('--'):
            indent = line[:len(line) - len(line.lstrip())]
            title = line.strip().lstrip('-').strip().strip('-/').strip()
            if title:
                lines.append(indent + (f'-- ----------- {title} -----------' if re.fullmatch(r'[A-Z][A-Z0-9_]*', title) else '-- ' + title))
        else:
            lines.append(line)
    text = '\n'.join(lines)
    text = TABLE.sub(format_table, text)
    if path.parent.name == 'schema':
        text = re.sub(r'-- [^\n]+\n(?=CREATE TABLE (?:\w+\.)?(\w+)\s*\()',
                      lambda match: f'-- ----------- {match[1]} -----------\n', text)
        text = re.sub(r'ALTER TABLE\s+([\w.]+)', r'ALTER TABLE \1', text)
        text = re.sub(r'PRIMARY KEY\s*\(', 'PRIMARY KEY (', text)
        text = re.sub(r'(REFERENCES\s+[\w.]+)\s*\(', r'\1 (', text)
        text = re.sub(r'REFERENCES\s{2,}', 'REFERENCES ', text)
        text = re.sub(r'USING INDEX\s*\n\(', 'USING INDEX (', text)
        # Indent subordinate ALTER/INDEX clauses; preserve table-column alignment.
        block = False
        inside_index = False
        result = []
        for line in text.splitlines():
            stripped = line.strip()
            if stripped.startswith(('ALTER TABLE ', 'CREATE INDEX ')):
                block = True
                result.append(stripped)
            elif block:
                if stripped:
                    if stripped == ');':
                        inside_index = False
                    result.append(('        ' if inside_index else '    ') + stripped)
                    if stripped == 'USING INDEX (':
                        inside_index = True
                else:
                    result.append('')
            else:
                result.append(line)
            if stripped.endswith(';'):
                block = False
                inside_index = False
        text = '\n'.join(result)
    if path.parent.name in ('id_generation', 'setup'):
        text = re.sub(r'^(INCREMENT BY|START WITH|NOMAXVALUE|NOCACHE|NOCYCLE|DEFAULT TABLESPACE|TEMPORARY TABLESPACE|QUOTA)(.*)$', r'    \1\2', text, flags=re.M)
    # One blank line between consecutive INSERT statements for readability.
    text = re.sub(r';\n(?=INSERT INTO)', ';\n\n', text)
    return re.sub(r'\n{3,}', '\n\n', text).strip() + '\n'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    changed = []
    paths = sorted(p for folder in ('sql', 'backup/sql', 'examples', 'tests/sql') for p in (ROOT / folder).rglob('*.sql'))
    for path in paths:
        old = path.read_text(encoding='utf-8')
        new = format_sql(path, old)
        if old != new:
            changed.append(str(path.relative_to(ROOT)))
            if not args.check:
                path.write_text(new, encoding='utf-8', newline='\n')
    if args.check and changed:
        raise SystemExit('Formatting required: ' + ', '.join(changed))
    print(f'PASS: {len(paths)} SQL files; {len(changed)} formatting changes.')


if __name__ == '__main__':
    main()
