-- File: sql/plsql/procedures/sohang.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- SO LUONG BAN TRONG NGAY, BAO GOM MAT HANG CHUA BAN
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.SOHANG (
    P_MCN  IN USER_CORE.NHANVIEN.MACHINHANH%TYPE,
    P_NGAY IN VARCHAR2
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    V_NGAY  DATE := TO_DATE(P_NGAY, 'FXDD-MM-YYYY');
    CURSOR C_ROWS IS
        SELECT HH.MAHANG, HH.TENHANG, NVL(S.TONG, 0) AS TONG
        FROM USER_CORE.HANGHOA HH
        LEFT JOIN (
            SELECT C.MAHANG, SUM(NVL(C.SOLUONG, 0)) AS TONG
            FROM USER_BANHANG.CHITIETHOADONBAN C
            JOIN USER_BANHANG.HOADONBAN H ON H.MAHDB = C.MAHDB
            JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
            WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
              AND H.NGAYMUA >= V_NGAY
              AND H.NGAYMUA < V_NGAY + 1
            GROUP BY C.MAHANG
        ) S ON S.MAHANG = HH.MAHANG
        ORDER BY HH.MAHANG;
BEGIN
    IF V_NGAY IS NULL OR V_NGAY > TRUNC(CURRENT_DATE) THEN
        RAISE_APPLICATION_ERROR(-20010, 'Ngay phai hop le va khong o tuong lai.');
    END IF;
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;

    FOR R IN C_ROWS LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHANG || ' | ' || R.TENHANG || ' | ' || R.TONG);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
