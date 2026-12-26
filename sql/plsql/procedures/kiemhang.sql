-- File: sql/plsql/procedures/kiemhang.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- HANG CAN NHAP THEO NGUONG TON KHO
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.KIEMHANG (
    P_MCN IN USER_CORE.HANG_CHINHANH.MACHINHANH%TYPE,
    P_SL  IN NUMBER
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    CURSOR C_ROWS IS
        SELECT H.MAHANG, H.TENHANG, T.SOLUONGTONKHO
        FROM USER_CORE.HANGHOA H
        JOIN USER_CORE.HANG_CHINHANH T ON T.MAHANG = H.MAHANG
        WHERE T.MACHINHANH = UPPER(TRIM(P_MCN))
          AND T.SOLUONGTONKHO <= P_SL
        ORDER BY T.SOLUONGTONKHO, H.MAHANG;
BEGIN
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;
    IF P_SL IS NULL OR P_SL < 0 THEN
        RAISE_APPLICATION_ERROR(-20013, 'Nguong ton kho phai >= 0.');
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
