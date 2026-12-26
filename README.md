# Hygge OracleDB

**Cơ sở dữ liệu quản lý bán lẻ đa chi nhánh trên Oracle Database**

Hygge OracleDB là dự án thực hành thiết kế và triển khai cơ sở dữ liệu quan hệ cho các nghiệp vụ bán hàng, nhập hàng, quản lý tồn kho và giao hàng. Dự án tập trung vào mô hình dữ liệu, tính toàn vẹn tham chiếu, tổ chức schema và lập trình PL/SQL ở tầng database.

**Công nghệ:** Oracle Database · SQL · PL/SQL · SQL\*Plus · Python 3 · Git

| Thành phần                              |  Quy mô |
| --------------------------------------- | ------: |
| Schema nghiệp vụ                        |       4 |
| Bảng quan hệ                            |      17 |
| Tablespace                              |       5 |
| Sequence / trigger sinh mã              | 10 / 10 |
| Index bổ sung ngoài các index ràng buộc |      10 |
| Bản ghi trong bộ dữ liệu khởi tạo       |     285 |

## Bài toán nghiệp vụ

Một hệ thống bán lẻ đa chi nhánh cần liên kết thông tin khách hàng, nhân viên, hàng hóa và giao dịch trong cùng một mô hình dữ liệu. Hygge tổ chức các nghiệp vụ đó thành bốn nhóm:

- **Danh mục và tồn kho:** quản lý khách hàng, nhóm khách, nhân viên, chức vụ, chi nhánh, hàng hóa, nhóm hàng và thương hiệu; lưu số lượng tồn theo từng cặp hàng hóa–chi nhánh.
- **Bán hàng:** lưu kênh bán, hóa đơn, chi tiết hàng bán, thông tin thanh toán, chiết khấu và giảm giá.
- **Nhập hàng:** quản lý nhà cung cấp, hóa đơn nhập, số lượng và đơn giá nhập theo từng mặt hàng.
- **Giao hàng:** liên kết phiếu vận đơn với hóa đơn bán và đối tác vận chuyển; lưu trạng thái giao, thời gian giao, phí vận chuyển và các khoản thu hộ.

Phạm vi hiện tại là tầng cơ sở dữ liệu và các script thực hành. Repository chưa có giao diện, API hoặc quy trình tự động cập nhật tồn kho khi phát sinh hóa đơn.

## Kiến trúc dữ liệu

Các bảng được chia theo schema để thể hiện ranh giới nghiệp vụ. Khóa ngoại liên schema và quyền `REFERENCES` kết nối dữ liệu giữa các nhóm.

```mermaid
flowchart LR
    CORE["USER_CORE<br/>Danh mục và tồn kho<br/>9 bảng"]
    SALES["USER_BANHANG<br/>Bán hàng<br/>3 bảng"]
    PURCHASE["USER_NHAPHANG<br/>Nhập hàng<br/>3 bảng"]
    SHIPPING["USER_GIAOHANG<br/>Giao hàng<br/>2 bảng"]

    SALES -->|"Tham chiếu khách hàng, nhân viên, hàng hóa"| CORE
    PURCHASE -->|"Tham chiếu nhân viên, hàng hóa"| CORE
    SHIPPING -->|"Tham chiếu hóa đơn bán"| SALES
```

| Schema          | Các bảng                                                                                                         |
| --------------- | ---------------------------------------------------------------------------------------------------------------- |
| `USER_CORE`     | `NHOMKHACH`, `KHACHHANG`, `CHUCVU`, `CHINHANH`, `NHANVIEN`, `NHOMHANG`, `THUONGHIEU`, `HANGHOA`, `HANG_CHINHANH` |
| `USER_BANHANG`  | `KENHBAN`, `HOADONBAN`, `CHITIETHOADONBAN`                                                                       |
| `USER_NHAPHANG` | `NHACUNGCAP`, `HOADONNHAP`, `CHITIETHOADONNHAP`                                                                  |
| `USER_GIAOHANG` | `DOITACGIAOHANG`, `PHIEUVANDON`                                                                                  |

Các bảng chi tiết hóa đơn dùng khóa chính ghép giữa mã hóa đơn và mã hàng. Bảng `HANG_CHINHANH` dùng khóa chính ghép giữa mã hàng và mã chi nhánh để phân biệt tồn kho của cùng một mặt hàng tại các địa điểm khác nhau.

## Điểm nổi bật về kỹ thuật

### Toàn vẹn dữ liệu

Sử dụng `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL` và `CHECK` để thể hiện các ràng buộc của mô hình. Một số trường như CCCD được ràng buộc duy nhất; số điện thoại được kiểm tra theo định dạng `0000-000-000` bằng `REGEXP_LIKE`.

Các quan hệ tham chiếu bao phủ khách hàng–hóa đơn, hóa đơn–chi tiết, hàng hóa–chi nhánh và hóa đơn bán–phiếu vận đơn. Xem mã tại [sql/schema](sql/schema).

### Sinh mã bằng PL/SQL

Mười cặp sequence và trigger `BEFORE INSERT FOR EACH ROW` sinh mã khi trường mã đầu vào là `NULL`. Mã gồm tiền tố nghiệp vụ và số thứ tự được định dạng bằng `LPAD`, ví dụ `KH00001`, `HH0001`, `HDB000001` và `VD000001`.

Logic sinh mã được đặt tại database để các lệnh INSERT dùng chung một cơ chế. Xem [sql/triggers](sql/triggers).

### Tổ chức lưu trữ và index

Năm tablespace phân tách dữ liệu dùng chung, bán hàng, nhập hàng, giao hàng và index. Cấu hình bao gồm dung lượng khởi tạo, `AUTOEXTEND` và giới hạn dung lượng.

Các index bổ sung được khai báo trên một số cột khóa ngoại, tên khách hàng/nhân viên/hàng hóa và cặp `(NGAYMUA, MAKH)` của hóa đơn bán. Đây là các lựa chọn thiết kế hỗ trợ truy vấn; dự án chưa có benchmark hoặc số liệu chứng minh mức cải thiện hiệu năng. Xem [sql/schema/05_indexes.sql](sql/schema/05_indexes.sql).

### Giao dịch và cập nhật đồng thời

Phần thực hành tồn kho minh họa vấn đề **lost update** và cách sử dụng `SELECT ... FOR UPDATE` kết hợp `COMMIT` để kiểm soát truy cập cùng một dòng dữ liệu.

Repository hiện có script của **session 2** từ bài gốc. Cần bổ sung và phối hợp session 1 để tái hiện đầy đủ kịch bản hai giao dịch; không chạy toàn bộ file như một bài kiểm thử tự động. Xem [hướng dẫn mô phỏng](examples/concurrency/README.md).

### Sao lưu và phục hồi với RMAN

Bổ sung chiến lược theo Chương 5 của báo cáo dự án: **Level 0 hằng tuần**, **Level 1 differential từ thứ Hai đến thứ Bảy** và **archivelog mỗi 4 giờ**, với recovery window 7 ngày và controlfile autobackup.

Thư mục `backup/` cung cấp script RMAN, công cụ chạy bằng PowerShell có log và mẫu phục hồi database/datafile. Tài liệu kèm hướng dẫn Windows Task Scheduler và khôi phục bảng khách hàng bằng Flashback Drop, bao gồm kiểm tra lại khóa ngoại. Đây là các script và quy trình thực hành; chưa xác minh backup/restore thực tế cho bản repository này.

Xem [hướng dẫn sao lưu và phục hồi](docs/backup-recovery.md) để chuẩn bị môi trường và thực hiện từng tình huống. RMAN chạy ở cấp database/CDB, khác với kết nối PDB dùng để cài đặt schema Hygge.

### Tổ chức triển khai và kiểm tra

Script được chia theo chức năng và thứ tự phụ thuộc: **khởi tạo cấu trúc → nạp dữ liệu → kiểm tra**. Mật khẩu schema được nhập khi chạy và không ghi cứng trong mã. Script cài đặt dừng khi gặp lỗi SQL hoặc lỗi hệ điều hành.

Python được sử dụng cho công cụ kiểm tra tĩnh; script SQL kiểm tra trạng thái đối tượng và số bản ghi sau khi triển khai.

## Cấu trúc repository

```text
Hygge-OracleDB/
├── sql/
│   ├── install.sql          # Khởi tạo cấu trúc và đối tượng database
│   ├── seed.sql             # Nạp dữ liệu theo thứ tự phụ thuộc
│   ├── verify.sql           # Kiểm tra trạng thái đối tượng và số bản ghi
│   ├── setup/               # Tablespace, user và quyền
│   ├── schema/              # Bảng, ràng buộc và index
│   ├── triggers/            # Sequence và trigger theo schema
│   └── data/                # Dữ liệu khởi tạo của bốn nhóm nghiệp vụ
├── backup/                  # RMAN, PowerShell và mẫu phục hồi
├── examples/concurrency/    # Thực hành cập nhật tồn kho đồng thời
├── scripts/check_sql.py     # Kiểm tra tĩnh, không kết nối Oracle
└── docs/                    # Đối chiếu mã nguồn và số bản ghi dự kiến
```

## Cấu hình môi trường

Sao chép file mẫu và điều chỉnh theo máy chủ Oracle:

```powershell
Copy-Item .env.example .env
```

Nếu đã có `.env`, sửa trực tiếp file hiện tại để giữ cấu hình. `.env` được Git bỏ qua; repository chỉ lưu [.env.example](.env.example).

| Biến | Ý nghĩa | Được sử dụng bởi |
| --- | --- | --- |
| `ORACLE_HOME` | Thư mục Oracle Home, chứa `bin/rman.exe` | Script backup |
| `ORACLE_SID` | SID của instance/CDB, không phải tên dịch vụ PDB | Script backup |
| `BACKUP_DIRECTORY` | Thư mục backup có sẵn trên máy chủ Oracle | Script backup |
| `RMAN_RETENTION_DAYS` | Recovery window, mặc định 7 ngày | Mode `configure` |
| `ORACLE_HOST`, `ORACLE_PORT` | Máy chủ và cổng listener | Tham chiếu khi kết nối |
| `ORACLE_SERVICE_NAME` | Tên dịch vụ PDB chứa Hygge | Tham chiếu khi kết nối |
| `ORACLE_ADMIN_USER` | Tài khoản quản trị, ví dụ `system` | Tham chiếu khi kết nối |
| `ORACLE_DATAFILE_DIRECTORY` | Thư mục datafile trên máy chủ | Tham chiếu khi chạy cài đặt |

Script backup tự đọc `.env` ở thư mục gốc repository:

```powershell
.\backup\run-backup.ps1 -Mode configure -CheckSyntax
.\backup\run-backup.ps1 -Mode level0
```

Lệnh thứ nhất chỉ kiểm tra cú pháp, lệnh thứ hai thực hiện backup. Để áp dụng recovery window hoặc cấu hình autobackup, chạy mode `configure` không có `-CheckSyntax` sau khi kiểm tra môi trường. Sửa số ngày trong `.env` chưa tự thay đổi cấu hình RMAN đã lưu.

Thứ tự ưu tiên: **tham số truyền trực tiếp → `.env` → biến môi trường của tiến trình**; riêng số ngày mặc định là 7 nếu chưa được đặt. Có thể chọn file khác bằng `-EnvFile`. File cấu hình dùng `KEY=VALUE`, hỗ trợ dấu nháy đơn/kép bao quanh giá trị; không thực thi lệnh, không thay biến và không hỗ trợ comment cuối dòng.

SQL*Plus/SQL Developer và các file SQL không tự đọc `.env`. Các biến kết nối/cài đặt trong bảng là thông tin tham chiếu; mật khẩu quản trị và mật khẩu schema vẫn được nhập tương tác. RMAN dùng xác thực hệ điều hành qua `target /`.

## Cài đặt và chạy

### Điều kiện chuẩn bị

- Oracle Database với PDB thử nghiệm trống; cú pháp của dự án hướng tới Oracle 19c.
- SQL\*Plus hoặc SQL Developer ở chế độ **Run Script (F5)**.
- Tài khoản quản trị, ví dụ `SYSTEM`, có quyền tạo tablespace, user, đối tượng liên schema, cấp quyền `REFERENCES` và đọc `DBA_OBJECTS`/`DBA_ERRORS`.
- Thư mục datafile tồn tại trên **máy chủ Oracle** và tài khoản dịch vụ Oracle có quyền ghi.
- Database và client hỗ trợ tiếng Việt. File SQL dùng UTF-8; với SQL\*Plus trên Windows, có thể đặt `NLS_LANG=.AL32UTF8` trước khi mở client.

### Các bước thực hiện

Clone repository và chuyển vào thư mục dự án:

```bash
git clone https://github.com/pmhieu27/Hygge-OracleDB.git
cd Hygge-OracleDB
sqlplus /nolog
```

Trong SQL\*Plus, kết nối trực tiếp vào PDB và chạy lần lượt:

```sql
CONNECT system@localhost:1521/TEN_DICH_VU_PDB
@sql/install.sql
@sql/seed.sql
@sql/verify.sql
```

Thay host, port và tên dịch vụ bằng cấu hình thực tế. Client hỏi mật khẩu quản trị khi kết nối. `install.sql` tiếp tục yêu cầu thư mục datafile và mật khẩu cho bốn schema.

Ví dụ thư mục datafile: `D:/app/oracle/oradata/NHOM1HYGGE`, không có dấu `/` cuối. Đường dẫn không chứa dấu nháy đơn hoặc `&`; mật khẩu nhập qua script không chứa dấu nháy kép hoặc `&`. Các đường dẫn `@@` bên trong script được tính theo thư mục của script.

**Lưu ý:** Bộ script dành cho lần cài đặt mới, không hỗ trợ chạy lặp trên dữ liệu đã tồn tại. DDL trong Oracle tự commit; rollback không xóa các đối tượng đã được tạo nếu quá trình cài đặt thất bại giữa chừng. Cần xử lý nguyên nhân và chuẩn bị lại môi trường thử nghiệm trước khi chạy lại.

## Truy vấn minh họa

Tra cứu tồn kho của từng mặt hàng theo chi nhánh, bằng tài khoản có quyền đọc các bảng tương ứng:

```sql
SELECT cn.MACHINHANH,
       cn.TENCHINHANH,
       hh.MAHANG,
       hh.TENHANG,
       ton.SOLUONGTONKHO
FROM USER_CORE.HANG_CHINHANH ton
JOIN USER_CORE.HANGHOA hh
  ON hh.MAHANG = ton.MAHANG
JOIN USER_CORE.CHINHANH cn
  ON cn.MACHINHANH = ton.MACHINHANH
ORDER BY cn.MACHINHANH, hh.MAHANG;
```

Truy vấn thể hiện cách bảng liên kết `HANG_CHINHANH` kết hợp danh mục hàng hóa và chi nhánh để cung cấp thông tin tồn kho.

## Kiểm tra và trạng thái xác minh

| Hình thức                       | Nội dung                                                                           | Trạng thái                                            |
| ------------------------------- | ---------------------------------------------------------------------------------- | ----------------------------------------------------- |
| Kiểm tra tĩnh                   | Đường dẫn include, số bảng/sequence/trigger, dấu kết thúc khối PL/SQL và số INSERT | Đã chạy thành công                                    |
| Đối chiếu nguồn                 | 285 lệnh INSERT và thứ tự dữ liệu so với file SQL ban đầu                          | Đã đối chiếu khi tổ chức lại repository               |
| Kiểm tra trên Oracle            | Đối tượng `INVALID`, lỗi biên dịch và số bản ghi trên 17 bảng                      | Có script; chưa xác minh thực thi cho bản tổ chức lại |
| Kiểm thử đồng thời và hiệu năng | Phối hợp hai session, execution plan và benchmark                                  | Chưa hoàn thiện                                       |

Chạy kiểm tra tĩnh với Python 3, không cần thư viện ngoài:

```bash
python scripts/check_sql.py
```

Sau khi cài đặt và nạp dữ liệu, chạy `@sql/verify.sql`. Script báo lỗi nếu có đối tượng `INVALID` hoặc số bản ghi khác kỳ vọng; tổng dữ liệu dự kiến là **285 bản ghi**. Xem [số bản ghi theo từng bảng](docs/seed-counts.md).
