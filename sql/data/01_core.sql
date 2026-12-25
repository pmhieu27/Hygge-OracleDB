--////////////////////////////////////////////////////////////////////--
--------------------------INSERT DATA-------------------------------
-- NHOMKHACH
INSERT INTO USER_CORE.NhomKhach (MaNhomKH, TenNhomKH, UuDai)
VALUES ('NK001', 'Hạng Thường', 0);
INSERT INTO USER_CORE.NhomKhach (MaNhomKH, TenNhomKH, UuDai)
VALUES ('NK002', 'Hạng Bạc', 3);
INSERT INTO USER_CORE.NhomKhach (MaNhomKH, TenNhomKH, UuDai)
VALUES ('NK003', 'Hạng Vàng', 5);
INSERT INTO USER_CORE.NhomKhach (MaNhomKH, TenNhomKH, UuDai)
VALUES ('NK004', 'Hạng Kim Cương', 8);
INSERT INTO USER_CORE.NhomKhach (MaNhomKH, TenNhomKH, UuDai)
VALUES ('NK005', 'Đối Tác', 9.5);
select * from USER_CORE.NhomKhach;
-- KHACHHANG
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Nguyễn Hữu Tài', 'NK004', '044198800046', TO_DATE('1988-07-07', 'YYYY-MM-DD'), '0901-200-300', '100 Lê Văn Sỹ, Q3, TP.HCM', 'https://www.facebook.com/taitvn', NULL, 670);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Trần Thị Hà', 'NK001', '045199500047', NULL, '0987-100-200', '25 Hàng Khay, Hoàn Kiếm, Hà Nội', 'https://www.facebook.com/hathitran', 'hatran@email.com', 5);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Mai Quốc Hùng', 'NK003', '046197000048', NULL, NULL, '40 Lý Thái Tổ, Đà Nẵng', 'https://www.facebook.com/hungmq', NULL, 315);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Lương Tuấn Kiệt', 'NK005', '047200000049', TO_DATE('2000-01-01', 'YYYY-MM-DD'), '0912-300-400', '77 Nguyễn Đình Chiểu, Q3, TP.HCM', 'https://www.facebook.com/kietluong', 'kietlt@email.com', 910);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Phan Gia Linh', 'NK002', '048199700050', NULL, '0978-400-500', '12 Phan Văn Trị, Gò Vấp, TP.HCM', 'https://www.facebook.com/linhgiaphan', NULL, 155);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Đỗ Văn Minh', 'NK004', '049197500051', TO_DATE('1975-11-11', 'YYYY-MM-DD'), NULL, '55 Bà Triệu, Hà Nội', 'https://www.facebook.com/minhdovan', 'minhdv@email.com', 600);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Hoàng Thị Mai', 'NK001', '050198200052', NULL, NULL, '90 Trần Phú, Nha Trang', 'https://www.facebook.com/maihoang', 'maiht@email.com', 10);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Vũ Thành Long', 'NK003', '051199300053', TO_DATE('1993-06-06', 'YYYY-MM-DD'), '0903-500-600', '10 Cộng Hòa, Tân Bình, TP.HCM', 'https://www.facebook.com/longvuthanh', NULL, 370);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Cao Minh Tiến', 'NK005', '052199900054', NULL, '0984-600-700', '200 Nguyễn Lương Bằng, Đà Nẵng', 'https://www.facebook.com/tiencm', 'tancm@email.com', 805);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Bùi Thị Ngọc', 'NK002', '053199900055', TO_DATE('1999-09-09', 'YYYY-MM-DD'), '0919-700-800', '150 Lê Văn Việt, Q9, TP.HCM', 'https://www.facebook.com/ngocbt', NULL, 290);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Trịnh Văn Hòa', 'NK004', NULL, NULL, NULL, '250 Xã Đàn, Hà Nội', NULL, NULL, 500);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Phạm Hồng Liên', 'NK001', '054198000056', TO_DATE('1980-02-14', 'YYYY-MM-DD'), '0976-800-900', '30 Phan Châu Trinh, Đà Nẵng', 'https://www.facebook.com/lienph', 'lienph@email.com', 25);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Đào Quốc Cường', 'NK003', '055199600057', TO_DATE('1996-03-28', 'YYYY-MM-DD'), '0905-900-000', '68 Trường Chinh, TP.HCM', 'https://www.facebook.com/cuongdq', NULL, 430);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Lý Thanh Phương', 'NK005', '056199400058', NULL, '0983-001-002', '12 Nguyễn Huệ, Q1, TP.HCM', 'https://www.facebook.com/phuonglythanh', 'phuonglt@email.com', 930);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Hồ Chí Thành', 'NK002', '057198700059', NULL, NULL, '55 Kim Đồng, Hải Phòng', 'https://www.facebook.com/thanhho', 'thanhhc@email.com', 125);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Chu Thị Thu', 'NK004', '058199000060', TO_DATE('1990-10-10', 'YYYY-MM-DD'), '0917-101-102', '10 Lý Tự Trọng, Q1, TP.HCM', 'https://www.facebook.com/thu.chu.thi', NULL, 705);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Nguyễn Đức Tài', 'NK001', '059197800061', TO_DATE('1978-04-18', 'YYYY-MM-DD'), NULL, '20 Nguyễn Thị Minh Khai, Hà Nội', 'https://www.facebook.com/tainguyenduc', NULL, 40);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Dương Thị Mai', 'NK003', '060199500062', NULL, '0902-202-203', '55 Phan Đình Phùng, Đà Nẵng', 'https://www.facebook.com/maiduongthi', NULL, 355);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Kim Văn Út', 'NK005', '061198500063', TO_DATE('1985-05-05', 'YYYY-MM-DD'), '0985-303-304', '140 Xô Viết Nghệ Tĩnh, Bình Thạnh', 'https://www.facebook.com/utkim', 'utkv@email.com', 895);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Lê Thị Xuân', 'NK002', '062200000064', NULL, NULL, '100 Trần Hưng Đạo, Huế', 'https://www.facebook.com/xuanlethi', 'xuanlt@email.com', 110);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Quách Văn Sỹ', 'NK004', '063199400065', TO_DATE('1994-07-27', 'YYYY-MM-DD'), '0914-404-405', '33 Hai Bà Trưng, Q1, TP.HCM', 'https://www.facebook.com/syqv', NULL, 680);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Trần Hữu Thiện', 'NK001', '064197900066', NULL, '0972-505-506', '77 Nguyễn Thái Học, Hà Nội', 'https://www.facebook.com/thientrhuu', NULL, 20);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Võ Thị Thu Thảo', 'NK003', '065200100067', TO_DATE('2001-12-03', 'YYYY-MM-DD'), NULL, '200 Phan Xích Long, Phú Nhuận', 'https://www.facebook.com/thaovtt', 'thaovtt@email.com', 405);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Hà Văn Đức', 'NK005', '066199200068', TO_DATE('1992-08-19', 'YYYY-MM-DD'), '0904-606-607', '180 Kim Mã, Ba Đình, Hà Nội', 'https://www.facebook.com/duchavan', NULL, 940);
INSERT INTO USER_CORE.KHACHHANG (TenKH, MaNhomKH, CCCD, NgaySinh, SDT, DiaChi, Facebook, Email, DiemTichLuy)
VALUES ('Huỳnh Anh Khoa', 'NK002', NULL, NULL, NULL, '88 Lý Thường Kiệt, Q10, TP.HCM', NULL, NULL, 100);
select * from USER_CORE.KHACHHANG;
-- CHUCVU
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('GD', 'Giám Đốc');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('TP', 'Trưởng Phòng');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('NVQL', 'Nhân Viên Quản Lý');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('NVCSKH', 'Nhân Viên Chăm Sóc Khách Hàng');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('NVKD', 'Nhân Viên Kinh Doanh');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('NVTC', 'Nhân Viên Kế Toán/Tài Chính');
INSERT INTO USER_CORE.ChucVu (MaChucVu, TenChucVu)
VALUES ('NVBH', 'Nhân Viên Bán Hàng');

-- CHINHANH
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNSG01', 'Sài Gòn - Quận 1', '123 Nguyễn Thị Minh Khai, P. Bến Thành, Q1, TP.HCM', '0283-821-234');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNHN01', 'Hà Nội - Hoàn Kiếm', '456 Lê Thái Tổ, P. Hàng Trống, Hoàn Kiếm, Hà Nội', '0243-921-567');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNDN01', 'Đà Nẵng - Hải Châu', '789 Bạch Đằng, P. Hải Châu 1, Hải Châu, Đà Nẵng', '0236-382-789');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNCT01', 'Cần Thơ - Ninh Kiều', '101 Phan Đình Phùng, P. Tân An, Ninh Kiều, Cần Thơ', '0292-383-012');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNHP01', 'Hải Phòng - Lê Chân', '202 Tô Hiệu, P. Trại Cau, Lê Chân, Hải Phòng', '0225-384-345');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNSG02', 'Sài Gòn - Quận 3', '500 CMT8, P. 11, Q3, TP.HCM', '0283-931-468');
INSERT INTO USER_CORE.ChiNhanh (MaChiNhanh, TenChiNhanh, DiaChi, SDT)
VALUES ('CNNA01', 'Nghệ An - Vinh', '33 Quang Trung, P. Quang Trung, TP. Vinh, Nghệ An', '0238-386-790');

-- NHANVIEN
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Trần Văn Giáp', 'GD', 'CNSG01', '010180000001', TO_DATE('1980-10-10', 'YYYY-MM-DD'), '0901-234-567', '123 Nguyễn Huệ, Q1, TP.HCM', 'giaptv@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Phạm Thị Thu', 'TP', 'CNHN01', '011185000002', TO_DATE('1985-05-20', 'YYYY-MM-DD'), '0987-654-321', '45 Hàng Khay, Hoàn Kiếm, Hà Nội', 'thupt@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Lê Văn Minh', 'TP', 'CNDN01', '012188000003', TO_DATE('1988-11-30', 'YYYY-MM-DD'), '0912-345-678', '60 Bạch Đằng, Hải Châu, Đà Nẵng', 'minhlv@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Nguyễn Thanh Tùng', 'NVQL', 'CNSG01', '013190000004', TO_DATE('1990-03-20', 'YYYY-MM-DD'), '0978-112-233', '78 Lý Tự Trọng, Q1, TP.HCM', 'tungnt@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Vũ Thị Thảo', 'NVCSKH', 'CNDN01', '014195000005', TO_DATE('1995-08-05', 'YYYY-MM-DD'), '0900-123-456', '125 Điện Biên Phủ, Đà Nẵng', 'thaovt@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Đào Thị Lan', 'NVKD', 'CNHN01', NULL, TO_DATE('1992-04-15', 'YYYY-MM-DD'), '0933-445-566', '100 Nguyễn Trãi, Thanh Xuân, Hà Nội', NULL);
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Hồ Văn Kiệt', 'NVBH', 'CNSG02', '015198900006', NULL, '0966-778-899', '150 Hoàng Hoa Thám, Q Bình Thạnh', NULL);
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Mai Anh Tuấn', 'NVTC', 'CNHN01', NULL, TO_DATE('1987-03-01', 'YYYY-MM-DD'), NULL, '180 Đê La Thành, Hà Nội', 'tuanma@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Cao Văn Lộc', 'NVKD', 'CNDN01', NULL, NULL, NULL, '200 Hùng Vương, Đà Nẵng', NULL);
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Trần Hữu Phúc', 'NVCSKH', 'CNSG02', '016199800007', TO_DATE('1998-12-12', 'YYYY-MM-DD'), NULL, '225 Phan Xích Long, Phú Nhuận', 'phucth@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Nguyễn Văn Chung', 'NVBH', 'CNHN01', NULL, TO_DATE('1994-06-25', 'YYYY-MM-DD'), '0986-554-433', '250 Giải Phóng, Hà Nội', 'chungnv@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Lê Thị Diệu', 'NVBH', 'CNDN01', NULL, TO_DATE('1996-03-03', 'YYYY-MM-DD'), '0917-009-988', '275 Lê Duẩn, Đà Nẵng', NULL);
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Bùi Thị Minh', 'NVTC', 'CNSG02', '018199300009', TO_DATE('1993-01-19', 'YYYY-MM-DD'), '0979-123-456', '300 Lạc Long Quân, Q11, TP.HCM', NULL);
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Đỗ Văn Quang', 'NVKD', 'CNHN01', NULL, NULL, '0908-765-432', '325 Phạm Văn Đồng, Cầu Giấy, Hà Nội', 'quangdv@congty.vn');
INSERT INTO USER_CORE.NHANVIEN (TENNV, MACHUCVU, MACHINHANH, CCCD, NGAYSINH, SDT, DIACHI, EMAIL)
VALUES ('Hoàng Văn Hùng', 'NVBH', 'CNDN01', '020199700011', NULL, NULL, '350 Ngô Quyền, Sơn Trà, Đà Nẵng', NULL);

-- NHOMHANG
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Bếp từ');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Tủ lạnh');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy giặt');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy xay');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Bếp ga');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Tivi');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Quạt');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Lò vi sóng');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Bàn là hơi');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy lọc nước');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy hút bụi');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy sấy tóc');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Máy pha cà phê');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Nồi cơm điện');
INSERT INTO USER_CORE.NhomHang (TenNhomHang) VALUES ('Camera an ninh');

-- THUONGHIEU
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Kangaroo');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Sunhouse');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Điện Quang');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Asiavina');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Karofi');
INSERT INTO USER_CORE.ThuongHIEU (TenThuongHieu) VALUES ('Goldsun');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Casper Việt Nam');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Viettronics');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('Sơn Hà');
INSERT INTO USER_CORE.ThuongHieu (TenThuongHieu) VALUES ('FPT Telecom');

-- HANGHOA
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Bếp từ đôi Inox', 'NH01', 'TH002', 'Đen', 1250000.00, 4.50);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Bếp từ âm kính', 'NH01', 'TH006', 'Đen', 2800000.00, 7.20);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Tủ lạnh 250L Inverter', 'NH02', 'TH007', 'Bạc', 6500000.00, 45.00);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy giặt cửa trên 8kg', 'NH03', 'TH008', 'Trắng', 5900000.00, NULL);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy xay sinh tố đa năng', 'NH04', 'TH002', 'Xanh lá', 850000.00, 1.80);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Bếp từ đơn 1 vùng nấu', 'NH01', 'TH002', 'Đen', 650000.00, 2.50);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Tivi 55 inch 4K Ultra HD', 'NH06', 'TH007', 'Đen', 9800000.00, 12.50);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Quạt treo tường 3 cánh', 'NH07', 'TH004', 'Xám', 520000.00, 3.00);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Lò vi sóng cơ 20L', 'NH08', 'TH002', 'Trắng', 1100000.00, 10.50);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Bàn là hơi nước công nghiệp', 'NH09', 'TH008', 'Xám', 650000.00, 1.20);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy lọc nước RO 9 lõi', 'NH10', 'TH005', 'Trắng', 4500000.00, 15.00);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy lọc nước UF 7 lõi', 'NH10', 'TH001', 'Bạc', 3200000.00, 12.80);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy hút bụi không dây', 'NH11', 'TH002', 'Xanh dương', 2100000.00, 2.50);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy sấy tóc Ion', 'NH12', 'TH003', 'Đen', 350000.00, 0.55);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Máy pha cà phê mini', 'NH13', 'TH002', 'Đen', 1600000.00, 3.10);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Nồi cơm điện cao tần 1.8L', 'NH14', 'TH006', 'Đỏ', 950000.00, NULL);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Camera IP ngoài trời', 'NH15', 'TH010', 'Trắng', 1800000.00, 0.80);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Tủ lạnh Inverter 400L', 'NH02', 'TH001', 'Đen', 11500000.00, 70.00);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Tivi 43 inch Full HD', 'NH06', 'TH008', 'Đen', 4900000.00, NULL);
INSERT INTO USER_CORE.HangHoa (TenHang, MaNhomHang, MaThuongHieu, MauSac, GiaBan, TrongLuong)
VALUES ('Quạt đứng điều khiển từ xa', 'NH07', 'TH004', 'Trắng', 900000.00, 5.50);

-- HANG_CHINHANH
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0001', 'CNSG01', 30, 'Tầng 2 - Kệ A01', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0001', 'CNDN01', 15, 'Khu B - Kệ 10', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0002', 'CNHN01', 22, 'Tầng 1 - Kệ C05', 8.50);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0003', 'CNSG01', 10, 'Kho lạnh - Vị trí 03', 10.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0003', 'CNSG02', 8, 'Tầng 3 - Kệ 1A', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0004', 'CNCT01', 18, 'Khu Điện Lạnh - Lối 2', 3.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0005', 'CNHP01', 45, 'Kệ Gia Dụng Nhỏ - Kệ 01', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0006', 'CNDN01', 35, 'Khu B - Kệ 11', 1.50);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0007', 'CNHN01', 12, 'Tầng 4 - Khu Tivi', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0007', 'CNSG02', 15, 'Tầng 3 - Khu Tivi 1', 10.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0008', 'CNSG01', 50, 'Khu Điện Gia Dụng - Kệ Q2', 2.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0009', 'CNDN01', 28, 'Khu Bếp - Kệ MVS', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0010', 'CNHP01', 40, 'Kệ Gia Dụng Nhỏ - Kệ 02', 4.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0011', 'CNSG02', 7, 'Khu Nước - Kệ 5B', 9.50);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0012', 'CNNA01', 11, 'Kho - Kệ LNS', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0013', 'CNHN01', 19, 'Tầng 1 - Kệ C06', 7.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0014', 'CNSG01', 60, 'Khu Làm Đẹp - Kệ 3D', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0015', 'CNCT01', 25, 'Quầy Cafe - Kệ 01', 3.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0016', 'CNHP01', 33, 'Kệ Bếp Nhỏ - Kệ 03', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0017', 'CNDN01', 20, 'Khu An Ninh - Kệ 07', 8.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0018', 'CNNA01', 6, 'Kho Lạnh - Vị trí 01', 10.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0019', 'CNCT01', 9, 'Tầng 4 - Khu Tivi', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0020', 'CNSG02', 48, 'Khu Điện Gia Dụng - Kệ Q3', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0002', 'CNSG01', 15, 'Tầng 2 - Kệ A02', 8.50);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0003', 'CNDN01', 12, 'Kho Lạnh - Vị trí 04', 10.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0004', 'CNHN01', 20, 'Khu Điện Lạnh - Lối 3', 3.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0005', 'CNSG02', 30, 'Kệ Gia Dụng Nhỏ - Kệ 02', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0008', 'CNNA01', 55, 'Khu Điện Gia Dụng - Kệ Q1', 2.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0010', 'CNSG01', 38, 'Kệ Gia Dụng Nhỏ - Kệ 03', 4.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0011', 'CNHN01', 10, 'Khu Nước - Kệ 6C', 9.50);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0013', 'CNDN01', 17, 'Khu A - Kệ 05', 7.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0014', 'CNCT01', 50, 'Kệ Làm Đẹp - Kệ 4E', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0015', 'CNNA01', 20, 'Quầy Cafe - Kệ 02', 3.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0016', 'CNSG01', 30, 'Kệ Bếp Nhỏ - Kệ 04', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0018', 'CNHN01', 7, 'Kho Lạnh - Vị trí 02', 10.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0019', 'CNHP01', 11, 'Tầng 4 - Khu Tivi', 0.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0020', 'CNDN01', 40, 'Khu Điện Gia Dụng - Kệ Q4', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0014', 'CNHN01', 45, 'Kệ Làm Đẹp - Kệ 3F', 5.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0017', 'CNSG01', 25, 'Khu An Ninh - Kệ 08', 8.00);
INSERT INTO USER_CORE.HANG_CHINHANH (MAHANG, MACHINHANH, SOLUONGTONKHO, VITRI, GIAMGIAHH)
VALUES ('HH0004', 'CNSG02', 15, 'Khu Điện Lạnh - Lối 4', 3.00);
