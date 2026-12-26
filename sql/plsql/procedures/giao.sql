-- File: sql/plsql/procedures/giao.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- VAN DON DANG GIAO CO HAN TRONG 24 GIO TOI
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.GIAO (
    P_MCN IN USER_CORE.NHANVIEN.MACHINHANH%TYPE
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    CURSOR C_ROWS IS
        SELECT H.MAHDB, V.MAVANDON, V.THOIGIANGIAODUKIEN, V.TRANGTHAIGIAO
        FROM USER_GIAOHANG.PHIEUVANDON V
        JOIN USER_BANHANG.HOADONBAN H ON H.MAHDB = V.MAHDB
        JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
        WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
          AND V.THOIGIANGIAODUKIEN >= CURRENT_DATE
          AND V.THOIGIANGIAODUKIEN < CURRENT_DATE + 1
          AND UPPER(TRIM(V.TRANGTHAIGIAO)) = UPPER('Đang vận chuyển')
        ORDER BY V.THOIGIANGIAODUKIEN, V.MAVANDON;
BEGIN
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;

    FOR R IN C_ROWS LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHDB || ' | ' || R.MAVANDON || ' | ' || TO_CHAR(R.THOIGIANGIAODUKIEN, 'DD-MM-YYYY HH24:MI') || ' | ' || R.TRANGTHAIGIAO);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
