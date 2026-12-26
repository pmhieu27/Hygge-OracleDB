-- ============================================================================
-- PROCEDURES
-- ============================================================================

SET ECHO OFF
SET VERIFY OFF
SET DEFINE OFF
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET SERVEROUTPUT ON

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
