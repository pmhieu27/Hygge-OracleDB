# Hygge OracleDB

Cơ sở dữ liệu Oracle quản lý bán hàng, nhập hàng, giao hàng và danh mục dùng chung của Hygge. Mã được tổ chức lại từ `Nhom1Hygge_Chay.sql` theo nghiệp vụ và thứ tự phụ thuộc.

## Cấu trúc repository

```text
sql/
  install.sql          # Tạo tablespace, user, bảng, index, sequence, trigger
  seed.sql             # Nạp dữ liệu từ file gốc
  verify.sql           # Kiểm tra đối tượng INVALID và số bản ghi
  setup/               # Tablespace và tài khoản
  schema/              # Bảng, ràng buộc, quyền REFERENCES và index
  triggers/            # Sequence và trigger sinh mã theo từng schema
  data/                # Dữ liệu theo từng schema
examples/concurrency/  # Mô phỏng cập nhật tồn kho, chạy thủ công
docs/                  # Đối chiếu nguồn và số bản ghi dự kiến
scripts/               # Kiểm tra tĩnh, không kết nối database
```

| Schema | Chức năng | Số bảng |
| --- | --- | ---: |
| `USER_CORE` | Khách hàng, nhân viên, chi nhánh, hàng hóa, tồn kho | 9 |
| `USER_BANHANG` | Kênh bán, hóa đơn bán và chi tiết | 3 |
| `USER_NHAPHANG` | Nhà cung cấp, hóa đơn nhập và chi tiết | 3 |
| `USER_GIAOHANG` | Đối tác giao hàng và phiếu vận đơn | 2 |

## Cách chạy

Chuẩn bị Oracle Database (cú pháp hướng tới Oracle 19c), SQL*Plus hoặc SQL Developer ở chế độ **Run Script (F5)**. Database cần hỗ trợ tiếng Việt; cấu hình mã hóa client tương ứng với file UTF-8. Với SQL*Plus trên Windows, có thể đặt biến môi trường `NLS_LANG=.AL32UTF8` trước khi mở client.

Dùng tài khoản quản trị, ví dụ SYSTEM, kết nối trực tiếp vào **PDB thử nghiệm trống**. Tài khoản cần quyền tạo tablespace/user, tạo đối tượng trong các schema, cấp quyền REFERENCES và đọc DBA_OBJECTS/DBA_ERRORS. Thư mục datafile phải tồn tại trên máy chủ Oracle và tài khoản dịch vụ Oracle phải có quyền ghi.

Từ thư mục gốc repository, mở SQL*Plus:

```text
sqlplus /nolog
CONNECT system@localhost:1521/TEN_DICH_VU_PDB
@sql/install.sql
@sql/seed.sql
@sql/verify.sql
```

Thay host, port và tên dịch vụ bằng cấu hình của bạn. SQL*Plus sẽ hỏi mật khẩu quản trị khi CONNECT; `install.sql` tiếp tục hỏi thư mục datafile và bốn mật khẩu schema. Ví dụ thư mục: `D:/app/oracle/oradata/NHOM1HYGGE` (không thêm dấu `/` cuối). Không nhập dấu nháy đơn hoặc `&` trong đường dẫn; mật khẩu nhập qua script không chứa dấu nháy kép hoặc `&`. Không ghi mật khẩu vào repository.

Chạy tuần tự **install → seed → verify**. Các đường dẫn `@@` bên trong script được tính theo thư mục của script. Có thể dùng đường dẫn tuyệt đối có dấu nháy kép nếu mở client ở thư mục khác, ví dụ `@"E:/h1eesu/Hygge OracleDB/sql/install.sql"`.

Các script dành cho lần cài đặt mới, không hỗ trợ chạy lặp trên dữ liệu đã tồn tại. DDL của Oracle tự commit; khi cài đặt dở dang, rollback không xóa được các đối tượng đã tạo. Script dừng khi gặp lỗi SQL/OS; cần kiểm tra lỗi và chuẩn bị lại môi trường thử nghiệm trước khi chạy lại. Không tự động xóa schema hay tablespace.

## Kiểm tra

Kiểm tra tĩnh bằng Python 3, không cần thư viện ngoài:

```text
python scripts/check_sql.py
```

Sau khi cài đặt và nạp dữ liệu, `sql/verify.sql` kiểm tra đối tượng INVALID và số bản ghi của cả 17 bảng, dự kiến tổng 285 bản ghi. Đối chiếu chi tiết tại [docs/seed-counts.md](docs/seed-counts.md).

Kiểm tra tĩnh không thay thế chạy trên Oracle. Bản tổ chức lại chưa được kiểm thử thực thi trên một database Oracle trong phiên chuẩn bị repository.

## Tài liệu

- [Nguồn và các điều chỉnh](docs/source-map.md)
- [Mô phỏng cập nhật đồng thời](examples/concurrency/README.md)

Dữ liệu trong `sql/data/` được giữ nguyên từ file cung cấp, bao gồm tên, thông tin liên hệ và CCCD. Đây là bộ dữ liệu đi kèm bài thực hành; repository không xác minh các giá trị này có phải dữ liệu giả lập hay không.
