-- ============================================================================
-- TAO BON USER VA QUOTA - MAT KHAU DUOC NHAP AN
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
ACCEPT password_core CHAR PROMPT 'Mat khau USER_CORE: ' HIDE
ACCEPT password_banhang CHAR PROMPT 'Mat khau USER_BANHANG: ' HIDE
ACCEPT password_nhaphang CHAR PROMPT 'Mat khau USER_NHAPHANG: ' HIDE
ACCEPT password_giaohang CHAR PROMPT 'Mat khau USER_GIAOHANG: ' HIDE

-- ============================================================================
-- USER: CHU SO HUU SCHEMA VA PHAN QUYEN
-- ============================================================================

-- USER CHUNG
CREATE USER "USER_CORE" IDENTIFIED BY "&&password_core"
    DEFAULT TABLESPACE "TBS_CORE"
    TEMPORARY TABLESPACE "TEMP"
    QUOTA UNLIMITED ON TBS_CORE
    QUOTA UNLIMITED ON TBS_INDEX;

-- USER BAN
CREATE USER "USER_BANHANG" IDENTIFIED BY "&&password_banhang"
    DEFAULT TABLESPACE "TBS_BANHANG"
    TEMPORARY TABLESPACE "TEMP"
    QUOTA UNLIMITED ON TBS_BANHANG
    QUOTA UNLIMITED ON TBS_INDEX;

-- USER NHAP
CREATE USER "USER_NHAPHANG" IDENTIFIED BY "&&password_nhaphang"
    DEFAULT TABLESPACE "TBS_NHAPHANG"
    TEMPORARY TABLESPACE "TEMP"
    QUOTA UNLIMITED ON TBS_NHAPHANG
    QUOTA UNLIMITED ON TBS_INDEX;

-- USER GIAO
CREATE USER "USER_GIAOHANG" IDENTIFIED BY "&&password_giaohang"
    DEFAULT TABLESPACE "TBS_GIAOHANG"
    TEMPORARY TABLESPACE "TEMP"
    QUOTA UNLIMITED ON TBS_GIAOHANG
    QUOTA UNLIMITED ON TBS_INDEX;

UNDEFINE password_core password_banhang password_nhaphang password_giaohang
