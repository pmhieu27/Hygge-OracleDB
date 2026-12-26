-- File: sql/plsql/procedures/giam.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- MAT HANG DANG GIAM GIA TAI CHI NHANH
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.GIAM (
    P_MCN IN USER_CORE.NHANVIEN.MACHINHANH%TYPE
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    CURSOR C_ROWS IS
        SELECT H.MAHANG, H.TENHANG, T.GIAMGIAHH
        FROM USER_CORE.HANGHOA H
        JOIN USER_CORE.HANG_CHINHANH T ON T.MAHANG = H.MAHANG
        WHERE T.MACHINHANH = UPPER(TRIM(P_MCN))
          AND NVL(T.GIAMGIAHH, 0) > 0
        ORDER BY H.MAHANG;
BEGIN
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;

    FOR R IN C_ROWS LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHANG || ' | ' || R.TENHANG || ' | ' || R.GIAMGIAHH);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
