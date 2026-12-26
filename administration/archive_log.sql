-- ============================================================================
-- BAT ARCHIVELOG - SYSDBA TAI CDB ROOT HOAC NON-CDB
-- ============================================================================
-- Script dung va khoi dong lai database; chi dung trong cua so bao tri.
-- Can cau hinh dich archive/FRA va du dung luong truoc khi thuc hien.

WHENEVER SQLERROR EXIT SQL.SQLCODE
ARCHIVE LOG LIST

SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;

ARCHIVE LOG LIST
