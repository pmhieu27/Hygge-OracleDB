-- Nhiem vu: Dat duong dan va dung luong FRA cua instance tu .env.

-- ============================================================================
-- CAU HINH FRA: DUONG DAN VA DUNG LUONG TU .ENV
-- ============================================================================

-- Requires SYSDBA, an existing writable directory and an instance using SPFILE.
SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

ALTER SYSTEM SET DB_RECOVERY_FILE_DEST_SIZE = &&FRA_SIZE SCOPE = BOTH;
ALTER SYSTEM SET DB_RECOVERY_FILE_DEST = '&&fra_dir' SCOPE = BOTH;

UNDEFINE fra_dir fra_size
SET DEFINE OFF
