-- File: sql/plsql/procedures/ttdh.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- TRA CUU VAN DON THEO SO DIEN THOAI
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.TTDH (
    P_SDT IN USER_CORE.KHACHHANG.SDT%TYPE
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    CURSOR C_ROWS IS
        SELECT H.MAHDB, K.TENKH, H.NGAYMUA, V.MAVANDON,
               V.THOIGIANGIAODUKIEN, V.TRANGTHAIGIAO
        FROM USER_CORE.KHACHHANG K
        JOIN USER_BANHANG.HOADONBAN H ON H.MAKH = K.MAKH
        JOIN USER_GIAOHANG.PHIEUVANDON V ON V.MAHDB = H.MAHDB
        WHERE K.SDT = TRIM(P_SDT)
        ORDER BY H.NGAYMUA, V.MAVANDON;
BEGIN
    IF P_SDT IS NULL THEN
        RAISE_APPLICATION_ERROR(-20014, 'Can nhap so dien thoai.');
    END IF;

    FOR R IN C_ROWS LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHDB || ' | ' || R.MAVANDON || ' | ' || R.TENKH || ' | ' || TO_CHAR(R.NGAYMUA, 'DD-MM-YYYY HH24:MI') || ' | ' || TO_CHAR(R.THOIGIANGIAODUKIEN, 'DD-MM-YYYY HH24:MI') || ' | ' || R.TRANGTHAIGIAO);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
