-- File: sql/plsql/business_triggers/capnhat.sql
-- Source: report 4.2.2.1; handles quantity, product and invoice changes.

-- ============================================================================
-- CAPNHAT: DIEU CHINH TON KHO TRONG CUNG GIAO DICH BAN HANG
-- ============================================================================

CREATE OR REPLACE TRIGGER USER_BANHANG.CAPNHAT
AFTER INSERT OR UPDATE OR DELETE ON USER_BANHANG.CHITIETHOADONBAN
FOR EACH ROW
DISABLE
DECLARE
    V_OLD_BRANCH USER_CORE.NHANVIEN.MACHINHANH%TYPE;
    V_NEW_BRANCH USER_CORE.NHANVIEN.MACHINHANH%TYPE;

    PROCEDURE APPLY_DELTA (
        P_BRANCH IN USER_CORE.HANG_CHINHANH.MACHINHANH%TYPE,
        P_ITEM   IN USER_CORE.HANG_CHINHANH.MAHANG%TYPE,
        P_DELTA  IN NUMBER
    ) IS
    BEGIN
        IF P_DELTA = 0 THEN
            RETURN;
        END IF;

        -- Atomic guarded update: concurrent sales cannot consume the same stock.
        UPDATE USER_CORE.HANG_CHINHANH
        SET SOLUONGTONKHO = SOLUONGTONKHO + P_DELTA
        WHERE MACHINHANH = P_BRANCH
          AND MAHANG = P_ITEM
          AND SOLUONGTONKHO IS NOT NULL
          AND SOLUONGTONKHO + P_DELTA >= 0;

        IF SQL%ROWCOUNT <> 1 THEN
            RAISE_APPLICATION_ERROR(-20021, 'Khong du ton kho hoac chua co hang tai chi nhanh.');
        END IF;
    END;
BEGIN
    IF INSERTING OR UPDATING THEN
        IF :NEW.SOLUONG IS NULL OR :NEW.SOLUONG <= 0 THEN
            RAISE_APPLICATION_ERROR(-20020, 'So luong ban phai lon hon 0.');
        END IF;

        SELECT N.MACHINHANH
        INTO V_NEW_BRANCH
        FROM USER_BANHANG.HOADONBAN H
        JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
        WHERE H.MAHDB = :NEW.MAHDB;
    END IF;

    IF DELETING OR UPDATING THEN
        IF :OLD.SOLUONG IS NULL OR :OLD.SOLUONG <= 0 THEN
            RAISE_APPLICATION_ERROR(-20022, 'Chi tiet cu co so luong khong hop le; can doi soat.');
        END IF;

        SELECT N.MACHINHANH
        INTO V_OLD_BRANCH
        FROM USER_BANHANG.HOADONBAN H
        JOIN USER_CORE.NHANVIEN N ON N.MANV = H.MANV
        WHERE H.MAHDB = :OLD.MAHDB;
    END IF;

    IF UPDATING AND :OLD.MAHANG = :NEW.MAHANG AND V_OLD_BRANCH = V_NEW_BRANCH THEN
        APPLY_DELTA(V_NEW_BRANCH, :NEW.MAHANG, :OLD.SOLUONG - :NEW.SOLUONG);
    ELSE
        IF DELETING OR UPDATING THEN
            APPLY_DELTA(V_OLD_BRANCH, :OLD.MAHANG, :OLD.SOLUONG);
        END IF;
        IF INSERTING OR UPDATING THEN
            APPLY_DELTA(V_NEW_BRANCH, :NEW.MAHANG, -:NEW.SOLUONG);
        END IF;
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20023, 'Hoa don hoac nhan vien khong ton tai.');
END;
/
