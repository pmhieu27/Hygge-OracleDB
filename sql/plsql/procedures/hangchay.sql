-- File: sql/plsql/procedures/hangchay.sql
-- Source: project report, section 4.2; adapted to the current schema.

-- ============================================================================
-- MAT HANG BAN CHAY NHAT TRONG NGAY
-- ============================================================================

CREATE OR REPLACE PROCEDURE USER_BANHANG.HANGCHAY (
    P_MCN  IN USER_CORE.NHANVIEN.MACHINHANH%TYPE,
    P_NGAY IN VARCHAR2
)
AUTHID DEFINER
IS
    V_DEM   PLS_INTEGER := 0;
    V_NGAY  DATE := TO_DATE(P_NGAY, 'FXDD-MM-YYYY');
BEGIN
    IF V_NGAY IS NULL OR V_NGAY > TRUNC(CURRENT_DATE) THEN
        RAISE_APPLICATION_ERROR(-20010, 'Ngay phai hop le va khong o tuong lai.');
    END IF;
    IF P_MCN IS NULL THEN
        RAISE_APPLICATION_ERROR(-20011, 'Can nhap ma chi nhanh.');
    END IF;

    FOR R IN (
        WITH SALES AS (
            SELECT C.MAHANG, HH.TENHANG, SUM(NVL(C.SOLUONG, 0)) AS TONG
            FROM USER_BANHANG.CHITIETHOADONBAN C
            JOIN USER_BANHANG.HOADONBAN H ON H.MAHDB = C.MAHDB
            JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
            JOIN USER_CORE.HANGHOA HH ON HH.MAHANG = C.MAHANG
            WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
              AND H.NGAYMUA >= V_NGAY
              AND H.NGAYMUA < V_NGAY + 1
            GROUP BY C.MAHANG, HH.TENHANG
        )
        SELECT MAHANG, TENHANG, TONG
        FROM SALES
        WHERE TONG = (SELECT MAX(TONG) FROM SALES)
        ORDER BY MAHANG
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(R.MAHANG || ' | ' || R.TENHANG || ' | ' || R.TONG);
        V_DEM := V_DEM + 1;
    END LOOP;

    IF V_DEM = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Khong co du lieu phu hop.');
    END IF;
END;
/
