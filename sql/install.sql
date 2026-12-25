SET ECHO OFF
SET VERIFY OFF
SET DEFINE ON
SET SQLBLANKLINES ON
SET SERVEROUTPUT ON
WHENEVER OSERROR EXIT FAILURE ROLLBACK
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
ALTER SESSION SET NLS_LENGTH_SEMANTICS = CHAR;

PROMPT Cai dat vao PDB thu nghiem rong bang tai khoan quan tri.
PROMPT Duong dan datafile la thu muc co san tren MAY CHU Oracle, khong co dau / cuoi.
ACCEPT datafile_dir CHAR PROMPT 'Thu muc datafile: '
PROMPT Mat khau khong chua dau nhay kep hoac ky tu &.
ACCEPT password_core CHAR PROMPT 'Mat khau USER_CORE: ' HIDE
ACCEPT password_banhang CHAR PROMPT 'Mat khau USER_BANHANG: ' HIDE
ACCEPT password_nhaphang CHAR PROMPT 'Mat khau USER_NHAPHANG: ' HIDE
ACCEPT password_giaohang CHAR PROMPT 'Mat khau USER_GIAOHANG: ' HIDE
@@setup/01_tablespaces.sql
@@setup/02_users.sql
UNDEFINE datafile_dir password_core password_banhang password_nhaphang password_giaohang
SET DEFINE OFF
@@schema/01_core.sql
@@schema/02_sales.sql
@@schema/03_purchasing.sql
@@schema/04_shipping.sql
@@schema/05_indexes.sql
@@triggers/01_core.sql
@@triggers/02_sales.sql
@@triggers/03_purchasing.sql
@@triggers/04_shipping.sql
PROMPT Da tao cau truc. Nap du lieu bang @sql/seed.sql tu thu muc goc repository.
