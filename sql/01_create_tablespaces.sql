-- ============================================================================
-- TAO TABLESPACE - THUC HIEN BOI DBA TRONG PDB DICH
-- ============================================================================

SET DEFINE ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
ACCEPT datafile_dir CHAR PROMPT 'Thu muc datafile tren may chu (dung /): '
DEFINE TBS_INITIAL = 50M
DEFINE TBS_NEXT = 20M
DEFINE TBS_MAX = 500M

-- ============================================================================
-- TABLESPACE: TO CHUC LUU TRU CHO BON NGHIEP VU VA INDEX
-- ============================================================================
-- ----------- TBS_BANHANG -----------
CREATE TABLESPACE TBS_BANHANG
    DATAFILE '&&datafile_dir/TBS_BANHANG.dbf'
        SIZE &&TBS_INITIAL
        AUTOEXTEND ON
            NEXT &&TBS_NEXT
            MAXSIZE &&TBS_MAX
    LOGGING
    ONLINE
    PERMANENT
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

-- ----------- TBS_NHAPHANG -----------
CREATE TABLESPACE TBS_NHAPHANG
    DATAFILE '&&datafile_dir/TBS_NHAPHANG.dbf'
        SIZE &&TBS_INITIAL
        AUTOEXTEND ON
            NEXT &&TBS_NEXT
            MAXSIZE &&TBS_MAX
    LOGGING
    ONLINE
    PERMANENT
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

-- ----------- TBS_GIAOHANG -----------
CREATE TABLESPACE TBS_GIAOHANG
    DATAFILE '&&datafile_dir/TBS_GIAOHANG.dbf'
        SIZE &&TBS_INITIAL
        AUTOEXTEND ON
            NEXT &&TBS_NEXT
            MAXSIZE &&TBS_MAX
    LOGGING
    ONLINE
    PERMANENT
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

-- ----------- TBS_CORE -----------
CREATE TABLESPACE TBS_CORE
    DATAFILE '&&datafile_dir/TBS_CORE.dbf'
        SIZE &&TBS_INITIAL
        AUTOEXTEND ON
            NEXT &&TBS_NEXT
            MAXSIZE &&TBS_MAX
    LOGGING
    ONLINE
    PERMANENT
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

-- ----------- TBS_INDEX -----------
CREATE TABLESPACE TBS_INDEX
    DATAFILE '&&datafile_dir/TBS_INDEX.dbf'
        SIZE &&TBS_INITIAL
        AUTOEXTEND ON
            NEXT &&TBS_NEXT
            MAXSIZE &&TBS_MAX
    LOGGING
    ONLINE
    PERMANENT
    EXTENT MANAGEMENT LOCAL AUTOALLOCATE
    SEGMENT SPACE MANAGEMENT AUTO;

UNDEFINE datafile_dir TBS_INITIAL TBS_NEXT TBS_MAX
