-- File: sql/setup/01_tablespaces.sql
-- Purpose: Module: create five tablespaces; datafile path and sizes are supplied from .env.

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
