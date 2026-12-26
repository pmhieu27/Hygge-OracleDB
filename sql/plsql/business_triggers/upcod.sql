-- File: sql/plsql/business_triggers/upcod.sql
-- Source: report 4.2.2.2; percentage discounts are divided by 100.

-- ============================================================================
-- UPCOD: TINH TIEN THU HO KHI THEM PHIEU VAN DON
-- ============================================================================

CREATE OR REPLACE TRIGGER USER_GIAOHANG.UPCOD
BEFORE INSERT ON USER_GIAOHANG.PHIEUVANDON
FOR EACH ROW
DISABLE
DECLARE
    V_TIENHANG  NUMBER;
    V_GIAMGIA   NUMBER;
    V_CHIETKHAU NUMBER;
    V_THANHTOAN NUMBER;
    V_COUNT     PLS_INTEGER;
BEGIN
    -- Unlinked shipments keep their supplied COD; no invoice total is available.
    IF :NEW.MAHDB IS NULL THEN
        RETURN;
    END IF;

    SELECT NVL(GIAMGIADIEMTICHLUY, 0), NVL(CHIETKHAU, 0), NVL(DATHANHTOAN, 0)
    INTO V_GIAMGIA, V_CHIETKHAU, V_THANHTOAN
    FROM USER_BANHANG.HOADONBAN
    WHERE MAHDB = :NEW.MAHDB;

    SELECT COUNT(*), NVL(SUM(NVL(DONGIA, 0) * NVL(SOLUONG, 0)
                           * (1 - NVL(GIAMGIA, 0) / 100)), 0)
    INTO V_COUNT, V_TIENHANG
    FROM USER_BANHANG.CHITIETHOADONBAN
    WHERE MAHDB = :NEW.MAHDB;

    IF V_COUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20031, 'Hoa don chua co chi tiet de tinh COD.');
    END IF;

    :NEW.COD := ROUND(GREATEST(0,
        V_TIENHANG * (1 - V_GIAMGIA / 100 - V_CHIETKHAU / 100)
        + NVL(:NEW.PHITHUHO, 0)
        + NVL(:NEW.PHIVANCHUYEN, 0)
        - V_THANHTOAN
    ), 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20030, 'Khong tim thay hoa don de tinh COD.');
END;
/
