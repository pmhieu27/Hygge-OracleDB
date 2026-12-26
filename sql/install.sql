-- Nhiem vu: Khoi tao tablespace, user, bang, rang buoc, index va bo sinh ma.

-- ============================================================================
-- CAI DAT: KHOI TAO TABLESPACE, USER VA DOI TUONG DATABASE
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
SET SQLBLANKLINES ON
SET SERVEROUTPUT ON
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
ALTER SESSION SET NLS_LENGTH_SEMANTICS = CHAR;

-- Inputs are supplied by scripts/run_database.py from .env.

@@setup/01_tablespaces.sql
@@setup/02_users.sql
UNDEFINE datafile_dir password_core password_banhang password_nhaphang password_giaohang tbs_initial tbs_next tbs_max
SET DEFINE OFF
@@schema/01_core.sql
@@schema/02_sales.sql
@@schema/03_purchasing.sql
@@schema/04_shipping.sql
@@schema/05_indexes.sql
@@id_generation/01_core.sql
@@id_generation/02_sales.sql
@@id_generation/03_purchasing.sql
@@id_generation/04_shipping.sql
PROMPT Structure created. Next: python scripts/run_database.py seed
