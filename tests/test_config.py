"""Regression checks for configuration validation and secret handling; no database access."""
from pathlib import Path
import tempfile
import unittest
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from project_config import ROOT, read_env
from run_database import build_input, redact
from run_recovery import build_commands


class ConfigurationTests(unittest.TestCase):
    def setUp(self):
        self.config = read_env(ROOT / '.env.example')
        self.config['ORACLE_SERVICE_NAME'] = 'TESTPDB'
        for key in self.config:
            if 'PASSWORD' in key:
                self.config[key] = 'TestOnly_987!'

    def test_install_reads_all_inputs_without_prompts(self):
        text = build_input(self.config, 'install')
        self.assertIn('DEFINE password_core = "TestOnly_987!"', text)
        self.assertIn('DEFINE tbs_initial = "50M"', text)
        self.assertIn('@sql/install.sql', text)
        self.assertNotIn('ACCEPT ', text)

    def test_seed_does_not_require_schema_passwords(self):
        self.config['USER_CORE_PASSWORD'] = ''
        self.assertIn('@sql/seed.sql', build_input(self.config, 'seed'))

    def test_plsql_demo_values_are_escaped_and_validated(self):
        self.config.update(PLSQL_BRANCH_ID='CNSG01', PLSQL_REPORT_DATE='01-01-2000',
                           PLSQL_STOCK_THRESHOLD='20', PLSQL_CUSTOMER_PHONE='0000-000-000',
                           PLSQL_SHIPPING_STATUS="Test's status")
        text = build_input(self.config, 'plsql-demo')
        self.assertIn("Test''s status", text)
        self.assertIn('@examples/plsql_reports.sql', text)
        self.config['PLSQL_REPORT_DATE'] = '31-02-2000'
        with self.assertRaises(ValueError):
            build_input(self.config, 'plsql-demo')

    def test_plsql_install_does_not_need_demo_values(self):
        self.assertIn('@sql/install_plsql.sql', build_input(self.config, 'plsql'))

    def test_missing_required_values_and_injection_rejected(self):
        for key, value in [('USER_CORE_PASSWORD', ''), ('ORACLE_HOST', 'localhost\nHOST x'),
                           ('ORACLE_ADMIN_PASSWORD', 'bad"password'),
                           ('ORACLE_DATAFILE_DIRECTORY', "D:/bad'path"),
                           ('ORACLE_PORT', '99999')]:
            with self.subTest(key=key):
                config = dict(self.config, **{key: value})
                with self.assertRaises(ValueError):
                    build_input(config, 'install')

    def test_output_redaction(self):
        self.assertNotIn('TestOnly_987!', redact('Error: TestOnly_987!', self.config))

    def test_sysdba_actions_use_instance_not_pdb_password(self):
        self.config['ORACLE_ADMIN_PASSWORD'] = ''
        self.assertIn('CONNECT / AS SYSDBA', build_input(self.config, 'preflight'))
        self.assertIn('DEFINE fra_size = "10G"', build_input(self.config, 'configure-fra'))

    def test_recovery_values_are_validated(self):
        self.config.update(RECOVERY_DBID='123', RECOVERY_CONTROLFILE_BACKUP='D:/backup/test.bkp',
                           RECOVERY_DATAFILE_ID='12')
        self.assertIn('SET DBID 123;', build_commands(self.config, 'database'))
        self.assertIn('RESTORE DATAFILE 12;', build_commands(self.config, 'datafile'))
        self.config['RECOVERY_DATAFILE_ID'] = '12; DELETE BACKUP'
        with self.assertRaises(ValueError):
            build_commands(self.config, 'datafile')

    def test_env_is_data_and_duplicate_keys_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / '.env'
            path.write_text('KEY="$(not-executed)"\n', encoding='utf-8')
            self.assertEqual(read_env(path)['KEY'], '$(not-executed)')
            path.write_text('KEY=one\nKEY=two\n', encoding='utf-8')
            with self.assertRaises(ValueError):
                read_env(path)


if __name__ == '__main__':
    unittest.main()
