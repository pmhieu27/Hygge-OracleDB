"""Prepare RMAN recovery from .env; default to syntax checking, never live recovery."""
import argparse
import os
import re
import subprocess

from project_config import ROOT, client, oracle_path, pattern_value, read_env, required


def build_commands(config, mode):
    template = ROOT / 'backup/recovery' / f'restore_{mode}.rman'
    text = template.read_text(encoding='utf-8')
    if mode in ('database', 'spfile'):
        dbid = pattern_value(config, 'RECOVERY_DBID', r'[1-9][0-9]*')
        backup = oracle_path(config, 'RECOVERY_CONTROLFILE_BACKUP')
        text = text.replace('&1', dbid).replace('&2', backup)
    else:
        file_id = pattern_value(config, 'RECOVERY_DATAFILE_ID', r'[1-9][0-9]*')
        text = text.replace('&1', file_id)
    return text + '\nEXIT;\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('mode', choices=('database', 'datafile', 'spfile'))
    parser.add_argument('--env-file', default=ROOT / '.env')
    parser.add_argument('--execute', action='store_true', help='Execute recovery on the configured instance instead of CHECKSYNTAX')
    args = parser.parse_args()
    try:
        config = read_env(args.env_file)
        binary = client(config, 'rman')
        sid = pattern_value(config, 'ORACLE_SID', r'[A-Za-z0-9_]+')
        commands = build_commands(config, args.mode)
        env = os.environ.copy()
        env.update(ORACLE_HOME=required(config, 'ORACLE_HOME'), ORACLE_SID=sid)
        options = ['target', '/'] if args.execute else ['checksyntax']
        result = subprocess.run([str(binary), *options], input=commands, encoding='utf-8',
                                errors='replace', capture_output=True, env=env, cwd=ROOT, check=False)
        output = result.stdout + result.stderr
        print(output, end='')
        if result.returncode or re.search(r'\b(?:RMAN|ORA)-\d+', output):
            raise SystemExit(1)
    except (ValueError, OSError) as error:
        raise SystemExit(str(error)) from None


if __name__ == '__main__':
    main()
