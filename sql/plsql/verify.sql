-- File: sql/plsql/verify.sql
-- Purpose: fail on missing/invalid PL/SQL units, even if CREATE printed only a warning.

-- ============================================================================
-- KIEM TRA BIEN DICH 10 NGHIEP VU VA 2 TRIGGER
-- ============================================================================

SET SERVEROUTPUT ON
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SELECT OWNER, NAME, TYPE, LINE, POSITION, TEXT
FROM DBA_ERRORS
WHERE OWNER IN ('USER_BANHANG', 'USER_GIAOHANG')
ORDER BY OWNER, NAME, SEQUENCE;

DECLARE
    V_COUNT PLS_INTEGER;
BEGIN
    SELECT COUNT(*) INTO V_COUNT
    FROM DBA_OBJECTS
    WHERE STATUS = 'VALID'
      AND (OWNER, OBJECT_NAME, OBJECT_TYPE) IN (
            ('USER_BANHANG', 'DOANHTHUNGAY', 'FUNCTION'),
            ('USER_BANHANG', 'TONGCK', 'FUNCTION'),
            ('USER_BANHANG', 'TIMKIEM', 'PROCEDURE'),
            ('USER_BANHANG', 'HANGCHAY', 'PROCEDURE'),
            ('USER_BANHANG', 'KIEMHANG', 'PROCEDURE'),
            ('USER_BANHANG', 'SOHANG', 'PROCEDURE'),
            ('USER_BANHANG', 'TTDH', 'PROCEDURE'),
            ('USER_BANHANG', 'CUOINGAY', 'PROCEDURE'),
            ('USER_BANHANG', 'GIAO', 'PROCEDURE'),
            ('USER_BANHANG', 'GIAM', 'PROCEDURE'),
            ('USER_BANHANG', 'CAPNHAT', 'TRIGGER'),
            ('USER_GIAOHANG', 'UPCOD', 'TRIGGER')
      );
    IF V_COUNT <> 12 THEN
        RAISE_APPLICATION_ERROR(-20040, 'Can du 12 doi tuong PL/SQL VALID. Xem DBA_ERRORS.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: 2 functions, 8 procedures and 2 business triggers are VALID.');
END;
/

SELECT OWNER, TRIGGER_NAME, STATUS
FROM DBA_TRIGGERS
WHERE (OWNER = 'USER_BANHANG' AND TRIGGER_NAME = 'CAPNHAT')
   OR (OWNER = 'USER_GIAOHANG' AND TRIGGER_NAME = 'UPCOD');
