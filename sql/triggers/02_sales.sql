-- File: sql/triggers/02_sales.sql
-- Purpose: Module: create sequences and row-level ID triggers.

-- ============================================================================
-- SEQUENCE VA TRIGGER SINH MA
-- ============================================================================

-- SEQUENCE HDB
CREATE SEQUENCE USER_BANHANG.HDB_SEQ
    INCREMENT BY 1
    START WITH 1
    NOMAXVALUE
    NOCACHE
    NOCYCLE;

-- TRIGGER HDB
CREATE OR REPLACE TRIGGER USER_BANHANG.HDB_MAHDB_TRG
BEFORE INSERT ON USER_BANHANG.HOADONBAN
FOR EACH ROW
DECLARE
    V_NEXTID NUMBER;
BEGIN
    IF INSERTING AND :NEW.MAHDB IS NULL THEN
        SELECT USER_BANHANG.HDB_SEQ.NEXTVAL INTO V_NEXTID FROM SYS.DUAL;
        :NEW.MAHDB := 'HDB' || LPAD(V_NEXTID, 6, '0');
    END IF;
END;
/
