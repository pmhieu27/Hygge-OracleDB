-- File: sql/seed.sql
-- Purpose: Entry point: insert the sample data in dependency order, then commit.

-- ============================================================================
-- DU LIEU MAU: NAP THEO THU TU PHU THUOC
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
SET SQLBLANKLINES ON
SET SERVEROUTPUT ON
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
ALTER SESSION SET NLS_LENGTH_SEMANTICS = CHAR;

SET DEFINE OFF
@@data/01_core.sql
@@data/02_sales.sql
@@data/03_purchasing.sql
@@data/04_shipping.sql
COMMIT;
PROMPT Da nap du lieu. Kiem tra bang @sql/verify.sql.
