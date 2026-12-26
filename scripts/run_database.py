"""Run SQL*Plus scripts with .env inputs sent through stdin, never argv or files."""
import argparse
import os
import re
import subprocess
from datetime import datetime

from project_config import ROOT, client, oracle_path, password, pattern_value, read_env, required

ACTIONS = {
    'install': 'sql/install.sql',
    'seed': 'sql/seed.sql',
    'verify': 'sql/checks/verify_seed.sql',
    'preflight': 'backup/sql/preflight.sql',
    'configure-fra': 'backup/sql/configure_fra.sql',
    'plsql': 'sql/install_plsql.sql',
    'plsql-verify': 'sql/checks/verify_plsql.sql',
    'plsql-demo': 'examples/plsql_reports.sql',
    'plsql-test': 'tests/sql/plsql_smoke.sql',
}


def build_input(config, action):
    lines = ['SET ECHO OFF', 'SET VERIFY OFF', 'SET DEFINE OFF',
             'WHENEVER OSERROR EXIT FAILURE ROLLBACK',
             'WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK']
    if action in ('preflight', 'configure-fra'):
        pattern_value(config, 'ORACLE_SID', r'[A-Za-z0-9_]+')
        lines.append('CONNECT / AS SYSDBA')
    else:
        user = pattern_value(config, 'ORACLE_ADMIN_USER', r'[A-Za-z][A-Za-z0-9_$#]*')
        host = pattern_value(config, 'ORACLE_HOST', r'[A-Za-z0-9.-]+')
        port = pattern_value(config, 'ORACLE_PORT', r'[0-9]{1,5}')
        if not 1 <= int(port) <= 65535:
            raise ValueError('ORACLE_PORT must be between 1 and 65535')
        service = pattern_value(config, 'ORACLE_SERVICE_NAME', r'[A-Za-z0-9_.-]+')
        secret = password(config, 'ORACLE_ADMIN_PASSWORD')
        lines.append(f'CONNECT {user}/"{secret}"@//{host}:{port}/{service}')
    definitions = {}
    if action == 'install':
        definitions['datafile_dir'] = oracle_path(config, 'ORACLE_DATAFILE_DIRECTORY')
        for schema in ('CORE', 'BANHANG', 'NHAPHANG', 'GIAOHANG'):
            definitions[f'password_{schema.lower()}'] = password(config, f'USER_{schema}_PASSWORD')
        for name in ('INITIAL', 'NEXT', 'MAX'):
            definitions[f'tbs_{name.lower()}'] = pattern_value(config, f'TABLESPACE_{name}_SIZE', r'[1-9][0-9]*[KMG]')
    if action == 'configure-fra':
        definitions['fra_dir'] = oracle_path(config, 'ORACLE_FRA_DIRECTORY')
        definitions['fra_size'] = pattern_value(config, 'ORACLE_FRA_SIZE', r'[1-9][0-9]*[KMG]')
    if action == 'plsql-demo':
        definitions['pl_branch'] = pattern_value(config, 'PLSQL_BRANCH_ID', r'[A-Za-z0-9_]{1,10}')
        date_text = pattern_value(config, 'PLSQL_REPORT_DATE', r'[0-9]{2}-[0-9]{2}-[0-9]{4}')
        try:
            datetime.strptime(date_text, '%d-%m-%Y')
        except ValueError:
            raise ValueError('PLSQL_REPORT_DATE must be a valid DD-MM-YYYY date') from None
        definitions['pl_date'] = date_text
        definitions['pl_stock'] = pattern_value(config, 'PLSQL_STOCK_THRESHOLD', r'[0-9]{1,4}')
        definitions['pl_phone'] = pattern_value(config, 'PLSQL_CUSTOMER_PHONE', r'[0-9]{4}-[0-9]{3}-[0-9]{3}')
        status = required(config, 'PLSQL_SHIPPING_STATUS')
        if len(status) > 20 or any(char in status for char in ('"', '&')):
            raise ValueError('Invalid PLSQL_SHIPPING_STATUS (max 20 characters, no double quotes or ampersands)')
        definitions['pl_status'] = status.replace("'", "''")
    lines.extend(f'DEFINE {key} = "{value}"' for key, value in definitions.items())
    lines.extend([f'@{ACTIONS[action]}', 'EXIT SUCCESS'])
    return '\n'.join(lines) + '\n'


def redact(output, config):
    for value in sorted((v for k, v in config.items() if 'PASSWORD' in k and v), key=len, reverse=True):
        output = output.replace(value, '[REDACTED]')
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=ACTIONS)
    parser.add_argument('--env-file', default=ROOT / '.env')
    parser.add_argument('--check-config', action='store_true', help='Validate inputs without connecting or running SQL')
    args = parser.parse_args()
    try:
        config = read_env(args.env_file)
        binary = client(config, 'sqlplus')
        text = build_input(config, args.action)
        if args.check_config:
            print(f'PASS: configuration for {args.action}; no database connection made.')
            return
        env = os.environ.copy()
        env['ORACLE_HOME'] = required(config, 'ORACLE_HOME')
        env['NLS_LANG'] = '.AL32UTF8'
        if args.action in ('preflight', 'configure-fra'):
            env['ORACLE_SID'] = required(config, 'ORACLE_SID')
        result = subprocess.run([str(binary), '-S', '-L', '/nolog'], input=text,
                                encoding='utf-8', errors='replace', capture_output=True,
                                cwd=ROOT, env=env, check=False)
        output = result.stdout + result.stderr
        print(redact(output, config), end='')
        if result.returncode or re.search(r'\b(?:ORA|SP2|PLS)-\d+', output):
            raise SystemExit(1)
    except (ValueError, OSError) as error:
        # Validation errors identify keys only, never their values.
        raise SystemExit(str(error)) from None


if __name__ == '__main__':
    main()
