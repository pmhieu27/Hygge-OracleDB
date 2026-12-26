# Hệ thống quản lý chuỗi siêu thị Hygge (Oracle Database)

Thiết kế cơ sở dữ liệu quan hệ và xây dựng xử lý nghiệp vụ bằng SQL, PL/SQL trên **Oracle Database 19c**. Hệ thống quản lý hàng hóa, khách hàng, tồn kho theo chi nhánh, nhập hàng, bán hàng đa kênh và giao vận; kèm báo cáo kinh doanh, mô phỏng giao dịch đồng thời và kịch bản sao lưu/phục hồi.

## Công nghệ và môi trường

| Thành phần                | Công nghệ                        |
| ------------------------- | -------------------------------- |
| Hệ quản trị cơ sở dữ liệu | Oracle Database 19c              |
| Ngôn ngữ                  | SQL, PL/SQL                      |
| Công cụ làm việc          | Oracle SQL Developer, SQL\*Plus  |
| Sao lưu và phục hồi       | RMAN, ARCHIVELOG, Flashback Drop |

## Thiết kế cơ sở dữ liệu

![Sơ đồ ERD hệ thống Hygge](docs/database_schema.png)

Dữ liệu được tổ chức thành **17 bảng trong 4 schema**, với 4 tablespace nghiệp vụ và `TBS_INDEX` dành cho chỉ mục.

| Schema          | Số bảng | Phạm vi quản lý                                                |
| --------------- | :-----: | -------------------------------------------------------------- |
| `USER_CORE`     |    9    | Khách hàng, nhân viên, chi nhánh, danh mục hàng hóa và tồn kho |
| `USER_BANHANG`  |    3    | Kênh bán, hóa đơn bán và chi tiết hóa đơn bán                  |
| `USER_NHAPHANG` |    3    | Nhà cung cấp, hóa đơn nhập và chi tiết hóa đơn nhập            |
| `USER_GIAOHANG` |    2    | Đối tác giao hàng và phiếu vận đơn                             |

### Danh mục bảng

| Schema          | Bảng                | Khóa chính             | Nội dung                                  |
| --------------- | ------------------- | ---------------------- | ----------------------------------------- |
| `USER_CORE`     | `NHOMKHACH`         | `MANHOMKH`             | Nhóm và ưu đãi khách hàng                 |
| `USER_CORE`     | `KHACHHANG`         | `MAKH`                 | Thông tin, nhóm và điểm khách hàng        |
| `USER_CORE`     | `CHUCVU`            | `MACHUCVU`             | Danh mục chức vụ                          |
| `USER_CORE`     | `CHINHANH`          | `MACHINHANH`           | Danh mục chi nhánh                        |
| `USER_CORE`     | `NHANVIEN`          | `MANV`                 | Nhân viên, chức vụ và chi nhánh           |
| `USER_CORE`     | `NHOMHANG`          | `MANHOMHANG`           | Nhóm hàng hóa                             |
| `USER_CORE`     | `THUONGHIEU`        | `MATHUONGHIEU`         | Danh mục thương hiệu                      |
| `USER_CORE`     | `HANGHOA`           | `MAHANG`               | Thuộc tính và giá bán hàng hóa            |
| `USER_CORE`     | `HANG_CHINHANH`     | `MAHANG`, `MACHINHANH` | Tồn kho, vị trí và giảm giá tại chi nhánh |
| `USER_BANHANG`  | `KENHBAN`           | `MAKENHBAN`            | Danh mục kênh bán                         |
| `USER_BANHANG`  | `HOADONBAN`         | `MAHDB`                | Thông tin đầu hóa đơn bán                 |
| `USER_BANHANG`  | `CHITIETHOADONBAN`  | `MAHDB`, `MAHANG`      | Số lượng, đơn giá và giảm giá từng hàng   |
| `USER_NHAPHANG` | `NHACUNGCAP`        | `MANCC`                | Thông tin nhà cung cấp                    |
| `USER_NHAPHANG` | `HOADONNHAP`        | `MAHDN`                | Thông tin đầu hóa đơn nhập                |
| `USER_NHAPHANG` | `CHITIETHOADONNHAP` | `MAHDN`, `MAHANG`      | Số lượng và đơn giá nhập                  |
| `USER_GIAOHANG` | `DOITACGIAOHANG`    | `MADTGH`               | Thông tin đơn vị giao hàng                |
| `USER_GIAOHANG` | `PHIEUVANDON`       | `MAVANDON`             | Trạng thái giao, phí và COD               |

## Các thành phần chính

- **Schema và ràng buộc:** 17 khóa chính, 18 khóa ngoại, các ràng buộc `CHECK`, `UNIQUE` và quyền truy cập chéo schema được cấp trực tiếp.
- **Index và dữ liệu mẫu:** 10 index bổ sung phục vụ tra cứu/JOIN, ngoài index cho khóa chính và unique; 285 bản ghi mẫu.
- **Sinh mã tự động:** 10 sequence và 10 trigger `BEFORE INSERT`.
- **Báo cáo SQL:** tồn kho theo chi nhánh, doanh thu, hàng bán chạy, khách hàng, nhà cung cấp và hiệu quả giao vận.

| Thành phần PL/SQL                | Nghiệp vụ                                                                                       |
| -------------------------------- | ----------------------------------------------------------------------------------------------- |
| `DOANHTHUNGAY`, `TONGCK`         | Tính doanh thu và tổng chiết khấu theo ngày, chi nhánh                                          |
| `TIMKIEM`, `TTDH`                | Tra cứu vận đơn theo chi nhánh, trạng thái hoặc số điện thoại                                   |
| `HANGCHAY`, `KIEMHANG`, `SOHANG` | Thống kê hàng bán chạy, kiểm tra tồn kho và số lượng bán                                        |
| `CUOINGAY`, `GIAO`, `GIAM`       | Xem tồn kho hiện tại, vận đơn sắp đến hạn và hàng đang giảm giá                                 |
| Trigger `CAPNHAT`                | Điều chỉnh tồn kho khi thêm/sửa/xóa chi tiết hóa đơn bán; kiểm tra số lượng và tồn kho khả dụng |
| Trigger `UPCOD`                  | Tính COD khi thêm vận đơn từ tiền hàng, giảm giá, phí và khoản đã thanh toán                    |

Phần giao dịch mô phỏng **Lost Update** và sử dụng `SELECT FOR UPDATE` để khóa dòng. Phần quản trị gồm **ARCHIVELOG**, backup RMAN **level 0**, **level 1 differential**, archived log, restore/recovery toàn database và **Flashback Drop**.

## 📂 Cấu trúc thư mục

```text
Hygge OracleDB/
├── README.md
├── .gitignore
├── docs/                         # ERD và sơ đồ quan hệ
├── sql/
│   ├── 01_create_tablespaces.sql  # Tạo 5 tablespace
│   ├── 02_create_users.sql        # Tạo 4 user/schema và quota
│   ├── 03_create_tables.sql       # Tạo bảng, khóa chính, CHECK và UNIQUE
│   ├── 04_grant_privileges.sql    # Cấp quyền và tạo khóa ngoại
│   ├── 05_create_indexes.sql      # Tạo index bổ sung
│   ├── 06_create_sequences.sql    # Tạo sequence sinh mã
│   └── 07_insert_sample_data.sql  # Nạp dữ liệu mẫu
├── plsql/
│   ├── auto_id_triggers.sql       # Trigger tự sinh mã
│   ├── functions.sql              # 2 function
│   ├── procedures.sql             # 8 procedure
│   └── business_triggers.sql      # 2 trigger nghiệp vụ và kiểm tra biên dịch
├── reports/                      # Báo cáo tồn kho và kinh doanh
├── transactions/                 # Hai session mô phỏng Lost Update và khóa dòng
├── screenshots/                  # Ảnh minh họa tồn kho trước và sau trigger
└── administration/
    ├── archive_log.sql            # Bật ARCHIVELOG
    ├── rman/                     # Cấu hình, backup và restore/recovery
    └── flashback/                # Khôi phục bảng từ recycle bin
```

## Thứ tự triển khai

Khởi tạo trên **schema mới**, bằng tài khoản DBA tại PDB đích. Sử dụng SQL\*Plus hoặc chế độ **Run Script** trong SQL Developer.

1. Thực hiện các file SQL **01–06** theo thứ tự để tạo cấu trúc, cấp quyền và tạo sequence.
2. Tạo trigger sinh mã trong `plsql/auto_id_triggers.sql`.
3. Nạp dữ liệu mẫu bằng SQL **07**, trước khi bật trigger nghiệp vụ.
4. Biên dịch lần lượt `functions.sql`, `procedures.sql`, `business_triggers.sql`. File cuối kiểm tra đủ 12 đối tượng nghiệp vụ `VALID` rồi bật 2 trigger.

Đường dẫn datafile được nhập tại file **01**; mật khẩu 4 user được nhập ẩn tại file **02**. Các script nhận tham số trực tiếp.

Các kịch bản giao dịch và quản trị được thực hiện riêng. ARCHIVELOG cần `SYSDBA` và cửa sổ bảo trì; RMAN dùng `SYSBACKUP` hoặc `SYSDBA` tại CDB root/non-CDB. [Chi tiết tham số và điều kiện backup/recovery](administration/rman/README.md).
