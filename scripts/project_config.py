"""Read the project's .env as data; validate values before SQL/RMAN interpolation."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]


def read_env(path):
    values = {}
    for number, raw in enumerate(Path(path).read_text(encoding='utf-8-sig').splitlines(), 1):
        line = raw.strip()
        if not line or line.startswith('#'):
            continue
        match = re.fullmatch(r'([A-Z][A-Z0-9_]*)\s*=\s*(.*)', line)
        if not match:
            raise ValueError(f'Invalid .env entry at line {number}')
        key, value = match.groups()
        value = value.strip()
        if value.startswith(('"', "'")):
            if len(value) < 2 or value[-1] != value[0]:
                raise ValueError(f'Unmatched .env quotes at line {number}')
            value = value[1:-1]
        if key in values:
            raise ValueError(f'Duplicate .env key: {key}')
        values[key] = value
    return values


def required(config, key):
    value = config.get(key, '')
    if not value or value.startswith(('YOUR_', 'CHANGE_ME')):
        raise ValueError(f'Fill {key} in .env')
    if any(ord(char) < 32 or ord(char) == 127 for char in value):
        raise ValueError(f'{key} cannot contain control characters')
    return value


def pattern_value(config, key, pattern):
    value = required(config, key)
    if not re.fullmatch(pattern, value):
        raise ValueError(f'Invalid format for {key}; see docs/project-guide.md')
    return value


def password(config, key):
    value = required(config, key)
    # Used in SQL*Plus CONNECT/DEFINE and Oracle double-quoted password syntax.
    if any(char in value for char in ('"', '&')) or not value.isascii():
        raise ValueError(f'{key} must be ASCII without double quotes or ampersands')
    return value


def oracle_path(config, key):
    value = required(config, key).replace('\\', '/').rstrip('/')
    if not re.fullmatch(r'[A-Za-z]:/[A-Za-z0-9_ ./-]+', value):
        raise ValueError(f'{key} must be an absolute Windows path without SQL metacharacters')
    return value


def client(config, executable):
    home = Path(required(config, 'ORACLE_HOME'))
    binary = home / 'bin' / (executable + '.exe')
    if not binary.is_file():
        raise ValueError(f'ORACLE_HOME must contain bin/{executable}.exe')
    return binary
