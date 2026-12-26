-- File: backup/sql/configure_fra.sql
-- Purpose: Set FRA from .env at root/instance level; invoked by run_database.py configure-fra.

-- ============================================================================
-- CAU HINH FRA: DUONG DAN VA DUNG LUONG TU .ENV
-- ============================================================================

-- Purpose: configure FRA at instance/root level using values provided by run_database.py.
-- Requires SYSDBA, an existing writable directory and an instance using SPFILE.
SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = &&FRA_SIZE SCOPE = BOTH;
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST = '&&fra_dir' SCOPE = BOTH;

UNDEFINE fra_dir fra_size
SET DEFINE OFF
