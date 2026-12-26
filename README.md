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

Phạm vi hiện tại là tầng cơ sở dữ liệu và các script thực hành. Repository chưa có giao diện hoặc API. Module PL/SQL bổ sung tự động điều chỉnh tồn kho khi thay đổi chi tiết hóa đơn bán và tính COD khi thêm phiếu vận đơn.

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

### Lập trình PL/SQL nghiệp vụ

Module bổ sung theo mục 4.2 của báo cáo gồm **2 function**, **8 procedure** và **2 trigger nghiệp vụ**, bên cạnh 10 trigger sinh mã. Các routine hỗ trợ báo cáo doanh thu/chiết khấu, hàng bán chạy, hàng cần nhập và tra cứu vận chuyển. Trigger CAPNHAT điều chỉnh tồn kho khi thay đổi chi tiết hóa đơn; UPCOD tính tiền thu hộ khi tạo vận đơn.

```powershell
# Sau khi đã tạo cấu trúc và nạp seed:
python scripts/run_database.py plsql
python scripts/run_database.py plsql-verify
python scripts/run_database.py plsql-demo
```

Tham số demo được đặt trong `.env`. Module có script kiểm tra biên dịch và kiểm thử giao dịch với ROLLBACK; chưa xác minh thực thi trên Oracle trong phiên bổ sung. Xem [tài liệu PL/SQL](docs/plsql.md) để biết điều kiện sử dụng, quy tắc tính và giới hạn.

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
│   ├── install_plsql.sql    # Cài routine và trigger nghiệp vụ sau seed
│   ├── plsql/               # Functions, procedures, business triggers và kiểm thử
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

## Cấu hình và chạy dự án

Toàn bộ cấu hình kết nối, mật khẩu, vị trí datafile, dung lượng tablespace, backup và phục hồi được quản lý tại **`.env`** ở thư mục gốc. File này không được đưa lên Git; [.env.example](.env.example) chứa các biến cần điền và không có mật khẩu thật.

Xem [hướng dẫn cấu hình và nhiệm vụ từng file](docs/project-guide.md) để biết giá trị bắt buộc cho từng thao tác. Các trường cần điền trước khi cài đặt gồm Oracle Home, host/port, dịch vụ PDB, tài khoản/mật khẩu quản trị, thư mục datafile và mật khẩu của bốn schema.

Chuẩn bị Oracle Database (hướng tới 19c), SQL*Plus và Python 3. File SQL dùng UTF-8; bộ chạy đặt NLS_LANG phù hợp. Tài khoản quản trị PDB phải có quyền tạo tablespace/user, đối tượng liên schema và đọc các view DBA cần thiết. Thư mục datafile trên máy chủ Oracle phải tồn tại và tài khoản dịch vụ có quyền ghi.

```powershell
# Chỉ sao chép nếu chưa có .env; sau đó chỉnh giá trị trong file.
Copy-Item .env.example .env

# Kiểm tra cấu hình, chưa kết nối database.
python scripts/run_database.py install --check-config

# Chạy trên PDB thử nghiệm mới sau khi đã điền cấu hình.
python scripts/run_database.py install
python scripts/run_database.py seed
python scripts/run_database.py verify
```

Bộ chạy truyền cấu hình qua stdin của SQL*Plus; mật khẩu không được ghi vào argv hoặc file SQL trung gian. Các file SQL là module được gọi theo đúng thứ tự, không tự đọc `.env` khi mở trực tiếp trong SQL Developer. `install.sql` không còn yêu cầu nhập bằng `ACCEPT`.

**Các script không hỗ trợ chạy lặp trên cấu trúc có sẵn.** DDL Oracle tự commit; rollback không xóa các đối tượng đã tạo nếu cài đặt lỗi giữa chừng.

Backup tiếp tục dùng PowerShell, với các giá trị đọc từ cùng `.env`:

```powershell
.\backup\run-backup.ps1 -Mode configure -CheckSyntax
.\backup\run-backup.ps1 -Mode level0
```

Lệnh đầu chỉ kiểm tra cú pháp, lệnh sau chạy backup thật khi môi trường đã sẵn sàng. Xem [hướng dẫn backup/recovery](docs/backup-recovery.md) trước khi vận hành hoặc phục hồi.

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

Sau khi cài đặt và nạp dữ liệu, chạy `python scripts/run_database.py verify`. Script báo lỗi nếu có đối tượng `INVALID` hoặc số bản ghi khác kỳ vọng; tổng dữ liệu dự kiến là **285 bản ghi**. Xem các số bản ghi kỳ vọng trong [sql/verify.sql](sql/verify.sql).

## Quy ước mã nguồn

SQL dùng 4 dấu cách để thụt dòng, căn thẳng tên cột/kiểu dữ liệu/ràng buộc, keyword viết hoa và giữ nguyên giá trị chuỗi. Tiêu đề lớn dùng khung `=`, phần nhỏ dùng gạch ngang. Mỗi file cài đặt có chú thích nhiệm vụ ở đầu file.

```powershell
python scripts/format_sql.py --check
python scripts/check_sql.py
python scripts/test_config.py
```

Chi tiết về định dạng, đầu vào và luồng chạy: [docs/project-guide.md](docs/project-guide.md).
