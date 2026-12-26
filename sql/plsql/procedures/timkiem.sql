-- File: sql/plsql/procedures/timkiem.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- TIM VAN DON THEO CHI NHANH VA TRANG THAI
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.TIMKIEM (
    P_MCN IN USER_CORE.NHANVIEN.MACHINHANH%TYPE,
    P_TT  IN USER_GIAOHANG.PHIEUVANDON.TRANGTHAIGIAO%TYPE
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
BEGIN
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;
    IF P_TT IS NULL THEN
        RAISE_APPLICATION_ERROR(-20012, 'Can nhap trang thai giao hang.');
    END IF;

    FOR R IN (
        SELECT H.MAHDB, H.NGAYMUA, V.MAVANDON, V.THOIGIANGIAODUKIEN
        FROM USER_BANHANG.HOADONBAN H
        JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
        JOIN USER_GIAOHANG.PHIEUVANDON V ON V.MAHDB = H.MAHDB
        WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
          AND UPPER(TRIM(V.TRANGTHAIGIAO)) = UPPER(TRIM(P_TT))
        ORDER BY H.NGAYMUA, V.MAVANDON
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHDB || ' | ' || R.MAVANDON || ' | ' || TO_CHAR(R.NGAYMUA, 'DD-MM-YYYY HH24:MI') || ' | ' || TO_CHAR(R.THOIGIANGIAODUKIEN, 'DD-MM-YYYY HH24:MI'));
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
