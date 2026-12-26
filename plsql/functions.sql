-- ============================================================================
-- FUNCTIONS
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE OFF
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET SERVEROUTPUT ON

-- ============================================================================
-- DOANH THU THEO NGAY VA CHI NHANH
-- ============================================================================

CREATE OR REPLACE FUNCTION USER_BANHANG.DOANHTHUNGAY (
    P_MCN   IN USER_CORE.NHANVIEN.MACHINHANH%TYPE,
    P_NGAY  IN VARCHAR2
) RETURN NUMBER
AUTHID DEFINER
IS
    V_NGAY      DATE := TO_DATE(P_NGAY, 'FXDD-MM-YYYY');
    V_KETQUA    NUMBER;
BEGIN
    IF P_MCN IS NULL OR V_NGAY IS NULL OR V_NGAY > TRUNC(CURRENT_DATE) THEN
        RAISE_APPLICATION_ERROR(-20010, 'Nhap chi nhanh va ngay hop le, khong o tuong lai.');
    END IF;

    SELECT NVL(SUM(T.TONG * (1 - NVL(H.CHIETKHAU, 0) / 100 - NVL(H.GIAMGIADIEMTICHLUY, 0) / 100)), 0)
    INTO V_KETQUA
    FROM USER_BANHANG.HOADONBAN H
    JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
    JOIN (
        SELECT MAHDB,
               SUM(NVL(DONGIA, 0) * NVL(SOLUONG, 0) * (1 - NVL(GIAMGIA, 0) / 100)) AS TONG
        FROM USER_BANHANG.CHITIETHOADONBAN
        GROUP BY MAHDB
    ) T ON T.MAHDB = H.MAHDB
    WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
      AND H.NGAYMUA >= V_NGAY
      AND H.NGAYMUA < V_NGAY + 1;

    RETURN V_KETQUA;
END;
/

-- ============================================================================
-- TONG CHIET KHAU HOA DON THEO NGAY
-- ============================================================================

CREATE OR REPLACE FUNCTION USER_BANHANG.TONGCK (
    P_MCN   IN USER_CORE.NHANVIEN.MACHINHANH%TYPE,
    P_NGAY  IN VARCHAR2
) RETURN NUMBER
AUTHID DEFINER
IS
    V_NGAY      DATE := TO_DATE(P_NGAY, 'FXDD-MM-YYYY');
    V_KETQUA    NUMBER;
BEGIN
    IF P_MCN IS NULL OR V_NGAY IS NULL OR V_NGAY > TRUNC(CURRENT_DATE) THEN
        RAISE_APPLICATION_ERROR(-20010, 'Nhap chi nhanh va ngay hop le, khong o tuong lai.');
    END IF;

    SELECT NVL(SUM(T.TONG * NVL(H.CHIETKHAU, 0) / 100), 0)
    INTO V_KETQUA
    FROM USER_BANHANG.HOADONBAN H
    JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
    JOIN (
        SELECT MAHDB,
               SUM(NVL(DONGIA, 0) * NVL(SOLUONG, 0) * (1 - NVL(GIAMGIA, 0) / 100)) AS TONG
        FROM USER_BANHANG.CHITIETHOADONBAN
        GROUP BY MAHDB
    ) T ON T.MAHDB = H.MAHDB
    WHERE N.MACHINHANH = UPPER(TRIM(P_MCN))
      AND H.NGAYMUA >= V_NGAY
      AND H.NGAYMUA < V_NGAY + 1;

    RETURN V_KETQUA;
END;
/
