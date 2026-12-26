-- File: sql/install_plsql.sql
-- Purpose: install report routines and business triggers AFTER the seed phase.

-- ============================================================================
-- CAI DAT PL/SQL: BAO CAO VA TU DONG HOA NGHIEP VU
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE OFF
SET SQLBLANKLINES ON
SET SERVEROUTPUT ON
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

@@plsql/01_grants.sql
@@plsql/functions/doanhthungay.sql
@@plsql/functions/tongck.sql
@@plsql/procedures/timkiem.sql
@@plsql/procedures/hangchay.sql
@@plsql/procedures/kiemhang.sql
@@plsql/procedures/sohang.sql
@@plsql/procedures/ttdh.sql
@@plsql/procedures/cuoingay.sql
@@plsql/procedures/giao.sql
@@plsql/procedures/giam.sql
@@plsql/business_triggers/capnhat.sql
@@plsql/business_triggers/upcod.sql

-- Do not enable triggers until every added unit has compiled successfully.
@@plsql/verify.sql
ALTER TRIGGER USER_BANHANG.CAPNHAT ENABLE;
ALTER TRIGGER USER_GIAOHANG.UPCOD ENABLE;

PROMPT PL/SQL installed. Next: python scripts/run_database.py plsql-test
