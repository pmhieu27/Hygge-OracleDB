-- File: examples/concurrency/session2.sql
-- Purpose: Run individual session-2 steps manually; coordinate with session 1.

-- ============================================================================
-- THUC HANH DONG THOI: LOST UPDATE VA KHOA DONG
-- ============================================================================

-- CÂU 9:Trừ tồn kho đồng thời: Mô phỏng Lỗi và Giải pháp
-- session2
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 30
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;
-- PHẦN A: MÔ PHỎNG TÌNH HUỐNG SAI (LOST UPDATE)
-- ----------- T0 -----------
SET TRANSACTION NAME 'Lost_Update_T2';
-- ----------- T1 -----------
SELECT SOLUONGTONKHO FROM USER_CORE.HANG_CHINHANH WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
-- ----------- T4 -----------
UPDATE USER_CORE.HANG_CHINHANH SET SOLUONGTONKHO = 25 WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
-- ----------- T5 -----------
COMMIT;

-- Chạy lệnh này sau T5:
SELECT SOLUONGTONKHO FROM USER_CORE.HANG_CHINHANH WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
-- Kết quả: 25 (SAI! Đáng lẽ phải là 20)

-- MÔ PHỎNG GIẢI PHÁP ĐÚNG (SELECT FOR UPDATE)
-- Chạy lệnh này trước khi bắt đầu mô phỏng:
UPDATE USER_CORE.HANG_CHINHANH
SET SOLUONGTONKHO = 30
WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
COMMIT;
-- ----------- T0 -----------
SET TRANSACTION NAME 'Safe_Sale_T2';
-- ----------- T2 -----------
SELECT SOLUONGTONKHO FROM USER_CORE.HANG_CHINHANH WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01' FOR UPDATE;
-- ----------- T6 -----------
UPDATE USER_CORE.HANG_CHINHANH SET SOLUONGTONKHO = SOLUONGTONKHO - 5 WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
-- ----------- T7 -----------
COMMIT;
-- Chạy lệnh này sau T7:
SELECT SOLUONGTONKHO FROM USER_CORE.HANG_CHINHANH WHERE MAHANG = 'HH0001' AND MACHINHANH = 'CNSG01';
-- Kết quả: 20 (ĐÚNG!)
