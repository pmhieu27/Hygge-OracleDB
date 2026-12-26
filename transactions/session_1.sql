-- ============================================================================
-- SESSION 1 - LOST UPDATE VA KHOA DONG
-- ============================================================================
-- Dung hai ket noi USER_CORE doc lap, tat autocommit, chi chay tung khoi duoc chon.
-- Khong chay toan bo file. Thu tu cac buoc duoc danh so chung cho hai session.
-- Du lieu demo: HH0001 / CNSG01. Ghi lai ton kho cu de hoan tra sau bai tap.
-- Chi thuc hien tren database thuc hanh, khi khong co giao dich khac.

-- ----------- CHUAN BI - CA HAI SESSION KHONG CON GIAO DICH MO -----------
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';

UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 30
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;

-- ============================================================================
-- A. LOST UPDATE - CA HAI SESSION DOC 30, MOI SESSION BAN 5
-- ============================================================================

-- A1: Doc 30. Sau do chuyen sang session 2 de thuc hien A2.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';

-- A3: Ung dung tinh 30 - 5 = 25 tu gia tri da doc. Sau do session 2 chay A4.
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 25
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;

-- A5: Sau A4, ton kho la 25 thay vi 20: mot lan ban da bi ghi de.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';

-- ============================================================================
-- B. KHOA DONG - CHUAN BI LAI TON KHO 30 SAU KHI KET THUC A
-- ============================================================================

UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 30
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;

-- B1: Giu khoa, chua COMMIT. Chuyen sang session 2 de thuc hien B2.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01'
FOR UPDATE;

-- B3: Session 2 dang cho khoa. Cap nhat 30 -> 25 roi nha khoa.
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = SOLUONGTONKHO - 5
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01'
  AND SOLUONGTONKHO >= 5;
COMMIT;

-- B5: Sau khi session 2 hoan tat B4, ton kho phai la 20.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';

-- ----------- HOAN TRA DU LIEU - CHI SAU KHI CA HAI SESSION DA COMMIT -----------
SET DEFINE ON
ACCEPT original_stock NUMBER PROMPT 'Ton kho truoc bai tap can khoi phuc: '
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = &original_stock
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;
UNDEFINE original_stock
