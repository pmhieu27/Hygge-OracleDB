-- ============================================================================
-- SESSION 2 - LOST UPDATE VA KHOA DONG
-- ============================================================================
-- Dung hai ket noi USER_CORE doc lap, tat autocommit, chi chay tung khoi duoc chon.
-- Khong chay toan bo file. Thu tu cac buoc duoc danh so chung cho hai session.
-- Du lieu demo: HH0001 / CNSG01. Ghi lai ton kho cu de hoan tra sau bai tap.
-- Chi thuc hien tren database thuc hanh, khi khong co giao dich khac.

-- ============================================================================
-- A. LOST UPDATE
-- ============================================================================

-- A2: Sau A1, truoc A3. Doc cung gia tri 30 va giu gia tri nay o ung dung.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';

-- A4: Chi sau khi session 1 COMMIT tai A3. Ghi 25 tu du lieu cu 30 - 5.
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 25
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;

-- ============================================================================
-- B. KHOA DONG
-- ============================================================================

-- B2: Sau B1. Lenh nay cho den khi session 1 COMMIT tai B3.
SELECT SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01'
FOR UPDATE;

-- B4: Chi sau khi B2 ket thuc; cap nhat tu gia tri hien tai 25 -> 20.
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = SOLUONGTONKHO - 5
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01'
  AND SOLUONGTONKHO >= 5;
COMMIT;
