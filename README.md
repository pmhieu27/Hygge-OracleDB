# Hygge OracleDB

**Cơ sở dữ liệu quản lý bán lẻ đa chi nhánh trên Oracle Database**

Hygge OracleDB tổ chức dữ liệu khách hàng, nhân viên, hàng hóa, tồn kho, bán hàng, nhập hàng và giao hàng trong một hệ thống quan hệ. Dự án tập trung vào thiết kế database, ràng buộc toàn vẹn, lập trình PL/SQL và quy trình sao lưu/phục hồi.

**Công nghệ:** Oracle Database · SQL · PL/SQL · SQL*Plus · RMAN · Python · PowerShell

| Thành phần | Quy mô |
| --- | ---: |
| Schema / bảng | 4 / 17 |
| Tablespace | 5 |
| Sequence / trigger sinh mã | 10 / 10 |
| Function / procedure nghiệp vụ | 2 / 8 |
| Trigger nghiệp vụ | 2 |
| Index bổ sung | 10 |
| Bản ghi mẫu | 285 |

## Kiến trúc và chức năng

```mermaid
flowchart LR
    SALES["USER_BANHANG<br/>Bán hàng: 3 bảng"] --> CORE["USER_CORE<br/>Danh mục và tồn kho: 9 bảng"]
    PURCHASE["USER_NHAPHANG<br/>Nhập hàng: 3 bảng"] --> CORE
    SHIPPING["USER_GIAOHANG<br/>Giao hàng: 2 bảng"] --> SALES
```

Các mũi tên thể hiện chiều phụ thuộc khóa ngoại giữa các schema.

- **Danh mục:** khách hàng, nhóm khách, nhân viên, chức vụ, chi nhánh, hàng hóa, nhóm hàng và thương hiệu.
- **Tồn kho:** quản lý số lượng theo cặp hàng hóa–chi nhánh; điều chỉnh khi thêm, sửa hoặc xóa chi tiết hóa đơn bán.
- **Bán/nhập hàng:** hóa đơn, chi tiết, số lượng, đơn giá, giảm giá và thanh toán.
- **Giao hàng:** đối tác vận chuyển, vận đơn, trạng thái, thời gian giao và tính COD khi tạo phiếu.
- **Báo cáo PL/SQL:** doanh thu, chiết khấu, hàng bán chạy, hàng cần nhập, tồn kho và tra cứu vận đơn.
- **Backup/recovery:** RMAN Level 0/1, archivelog, kiểm tra bản sao và mẫu phục hồi SPFILE/controlfile/datafile.

Các bảng dùng PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL và CHECK. Sequence kết hợp trigger sinh mã như `KH00001` và `HDB000001`. Khóa chính ghép thể hiện chi tiết hóa đơn và tồn kho theo chi nhánh. Các index hỗ trợ một số khóa ngoại và truy vấn tra cứu; chưa có benchmark hiệu năng.

Dự án cung cấp tầng database và công cụ vận hành, chưa có giao diện hoặc API.

## Cấu trúc thư mục

```text
sql/
  install.sql             # Điều phối tạo cấu trúc database
  seed.sql                # Điều phối nạp dữ liệu mẫu
  install_plsql.sql       # Điều phối cài nghiệp vụ sau seed
  setup/                  # Tablespace, user, quota và quyền
  schema/                 # Bảng, ràng buộc và index
  id_generation/          # Sequence và trigger sinh mã
  data/                   # Dữ liệu mẫu theo schema
  plsql/
    01_grants.sql         # Quyền trực tiếp cho PL/SQL liên schema
    functions/            # Hàm tính doanh thu và chiết khấu
    procedures/           # Thủ tục báo cáo và tra cứu
    business_triggers/    # Tồn kho và COD
  checks/                 # Kiểm tra dữ liệu mẫu và biên dịch PL/SQL
backup/                   # RMAN, kiểm tra instance và cấu hình FRA
scripts/                  # Bộ chạy, đọc .env, format và kiểm tra tĩnh
examples/                 # Ví dụ gọi nghiệp vụ, không chạy khi cài đặt
tests/                    # Kiểm thử Python và giao dịch SQL có rollback
docs/                     # Hướng dẫn cấu hình, nghiệp vụ và vận hành
```

Xem [nhiệm vụ từng file và các lệnh chạy](docs/project-guide.md).

## Cấu hình và cài đặt

Chuẩn bị Oracle Database (hướng tới 19c), SQL*Plus và Python 3. Điền thông tin vào **`.env`** tại thư mục gốc; file riêng này không được Git theo dõi. [.env.example](.env.example) liệt kê các biến và để trống mật khẩu.

```powershell
# Chỉ sao chép nếu chưa có .env, sau đó chỉnh giá trị.
Copy-Item .env.example .env

# Kiểm tra đầu vào, chưa kết nối database.
python scripts/run_database.py install --check-config

# Chạy lần lượt trên PDB thử nghiệm mới.
python scripts/run_database.py install
python scripts/run_database.py seed
python scripts/run_database.py verify
python scripts/run_database.py plsql
python scripts/run_database.py plsql-verify
```

Tài khoản quản trị cần quyền tạo đối tượng liên schema và đọc các view DBA. Thư mục datafile phải tồn tại trên máy chủ Oracle. Bộ chạy đọc `.env`, truyền thông tin qua stdin của SQL*Plus và không ghi mật khẩu vào tham số tiến trình hoặc file SQL trung gian.

Cài nghiệp vụ **sau seed** để trigger tồn kho/COD không xử lý lại dữ liệu mẫu. Không chạy install/seed lặp trên database đã có dữ liệu. DDL Oracle tự commit, nên rollback không thể xóa các đối tượng đã tạo khi cài đặt lỗi giữa chừng.

## Sử dụng và kiểm thử

```powershell
# Báo cáo chỉ đọc, với các biến PLSQL_* trong .env.
python scripts/run_database.py plsql-demo

# Kiểm thử nghiệp vụ trên PDB thử nghiệm; tự rollback dữ liệu TEST*.
python scripts/run_database.py plsql-test

# Kiểm tra không kết nối database.
python scripts/format_sql.py --check
python scripts/check_sql.py
python -m unittest discover -s tests -v
```

Tài liệu [PL/SQL](docs/plsql.md) mô tả từng routine, quy tắc tính và giới hạn. Tài liệu [backup/recovery](docs/backup-recovery.md) hướng dẫn chạy RMAN và thiết lập lịch sao lưu.

SQL được thống nhất UTF-8, LF, thụt 4 dấu cách, căn thẳng các khai báo cột và dùng hai cấp tiêu đề comment. Kiểm tra tĩnh bao gồm định dạng, đường dẫn gọi script, đối tượng, kiểu `%TYPE`, ràng buộc và số INSERT. Mọi file SQL còn lại đều thuộc một luồng chạy xác định.

**Trạng thái xác minh:** kiểm tra tĩnh và kiểm thử cấu hình đã đạt; RMAN đã qua CHECKSYNTAX. Chưa xác minh biên dịch PL/SQL, DML và phục hồi trên Oracle thực tế. Các kiểm tra không kết nối database không thay thế kiểm thử tích hợp.
