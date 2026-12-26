-- File: sql/plsql/demo.sql
-- Purpose: read-only demonstrations; parameters supplied from .env by run_database.py.

-- ============================================================================
-- VI DU GOI 10 NGHIEP VU PL/SQL
-- ============================================================================

SET SERVEROUTPUT ON
SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

BEGIN
    DBMS_OUTPUT.PUT_LINE('DOANHTHUNGAY: ' || USER_BANHANG.DOANHTHUNGAY('&&pl_branch', '&&pl_date'));
    DBMS_OUTPUT.PUT_LINE('TONGCK: ' || USER_BANHANG.TONGCK('&&pl_branch', '&&pl_date'));
    USER_BANHANG.TIMKIEM('&&pl_branch', '&&pl_status');
    USER_BANHANG.HANGCHAY('&&pl_branch', '&&pl_date');
    USER_BANHANG.KIEMHANG('&&pl_branch', &&PL_STOCK);
    USER_BANHANG.SOHANG('&&pl_branch', '&&pl_date');
    USER_BANHANG.TTDH('&&pl_phone');
    USER_BANHANG.CUOINGAY('&&pl_branch');
    USER_BANHANG.GIAO('&&pl_branch');
    USER_BANHANG.GIAM('&&pl_branch');
END;
/

UNDEFINE pl_branch pl_date pl_stock pl_phone pl_status
SET DEFINE OFF
