-- File: sql/plsql/procedures/cuoingay.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- TON KHO HIEN TAI CUA CHI NHANH
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.CUOINGAY (
    P_MCN IN USER_CORE.NHANVIEN.MACHINHANH%TYPE
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    CURSOR C_ROWS IS
        SELECT H.MAHANG, H.TENHANG, T.SOLUONGTONKHO
        FROM USER_CORE.HANGHOA H
        JOIN USER_CORE.HANG_CHINHANH T ON T.MAHANG = H.MAHANG
        WHERE T.MACHINHANH = UPPER(TRIM(P_MCN))
        ORDER BY H.MAHANG;
BEGIN
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;

    FOR R IN C_ROWS LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHANG || ' | ' || R.TENHANG || ' | ' || R.SOLUONGTONKHO);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
