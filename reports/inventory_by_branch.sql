-- ============================================================================
-- BAO CAO TON KHO THEO CHI NHANH
-- ============================================================================

SELECT T.MAHANG,
       H.TENHANG,
       T.MACHINHANH,
       C.TENCHINHANH,
       T.SOLUONGTONKHO,
       T.VITRI
FROM USER_CORE.HANG_CHINHANH T
JOIN USER_CORE.HANGHOA H ON H.MAHANG = T.MAHANG
JOIN USER_CORE.CHINHANH C ON C.MACHINHANH = T.MACHINHANH
ORDER BY T.MAHANG, T.MACHINHANH;
