# Hướng dẫn file, cấu hình và kiểm tra

## 1. Bắt đầu từ đâu?

Chỉnh **duy nhất `.env` ở thư mục gốc** để điền cấu hình máy chủ, tài khoản và mật khẩu. File này được Git bỏ qua; [.env.example](../.env.example) là mẫu công khai và để trống mật khẩu. Giữ quyền đọc `.env` cho tài khoản của bạn vì mật khẩu trong file là văn bản thuần.

Nếu chưa có `.env`, sao chép `.env.example`. Nếu đã có, chỉnh trực tiếp và không ghi đè các giá trị đang sử dụng.

```powershell
Copy-Item .env.example .env
```

Không cần chỉnh tên schema, tên bảng hoặc câu lệnh SQL để đổi thông tin kết nối. `ORACLE_SID` chỉ instance/CDB; `ORACLE_SERVICE_NAME` là dịch vụ PDB chứa bốn schema Hygge. Tablespace dùng chung hiện mang tên **TBS_CORE**, theo bản mã đã chỉnh.

## 2. Các giá trị phải nhập trong .env

| Biến | Điền gì? | Khi nào bắt buộc? |
| --- | --- | --- |
| `ORACLE_HOME` | Oracle Home thực tế, có `bin/sqlplus.exe` và `bin/rman.exe` | Tất cả bộ chạy |
| `ORACLE_HOST` | IP hoặc hostname máy chủ, không kèm giao thức | install / seed / verify |
| `ORACLE_PORT` | Cổng listener, mặc định 1521 | install / seed / verify |
| `ORACLE_SERVICE_NAME` | Dịch vụ PDB thực tế; thay `YOUR_PDB_SERVICE` | install / seed / verify |
| `ORACLE_ADMIN_USER` | Tài khoản quản trị của PDB, mặc định `system` | install / seed / verify |
| `ORACLE_ADMIN_PASSWORD` | Mật khẩu tài khoản trên; không có giá trị mẫu | install / seed / verify |
| `ORACLE_DATAFILE_DIRECTORY` | Thư mục datafile có sẵn trên máy chủ Oracle | install |
| `USER_CORE_PASSWORD` | Mật khẩu mới cho USER_CORE | install |
| `USER_BANHANG_PASSWORD` | Mật khẩu mới cho USER_BANHANG | install |
| `USER_NHAPHANG_PASSWORD` | Mật khẩu mới cho USER_NHAPHANG | install |
| `USER_GIAOHANG_PASSWORD` | Mật khẩu mới cho USER_GIAOHANG | install |
| `TABLESPACE_INITIAL_SIZE` | Dung lượng ban đầu, mặc định `50M` | install |
| `TABLESPACE_NEXT_SIZE` | Mỗi lần tự tăng, mặc định `20M` | install |
| `TABLESPACE_MAX_SIZE` | Giới hạn mỗi datafile, mặc định `500M` | install |
| `ORACLE_SID` | SID instance trên máy chạy Oracle | backup, recovery, preflight, configure-fra |
| `BACKUP_DIRECTORY` | Thư mục backup đã tồn tại trên máy chủ | backup |
| `RMAN_RETENTION_DAYS` | Recovery window, mặc định `7` | backup mode configure |
| `ORACLE_FRA_DIRECTORY` | Thư mục FRA có sẵn trên máy chủ | configure-fra |
| `ORACLE_FRA_SIZE` | Dung lượng FRA, mặc định `10G` | configure-fra |
| `RECOVERY_DBID` | DBID lấy từ preflight / hồ sơ backup | recovery database |
| `RECOVERY_CONTROLFILE_BACKUP` | Đường dẫn backup piece chứa controlfile | recovery database |
| `RECOVERY_DATAFILE_ID` | FILE_ID tuyệt đối đã xác minh đúng PDB và file hỏng | recovery datafile |

Chỉ điền nhóm tương ứng với thao tác cần chạy. Ví dụ nạp dữ liệu không yêu cầu mật khẩu tạo bốn user hoặc DBID phục hồi. Giá trị mật khẩu chưa được tự tạo; bộ chạy báo tên biến còn thiếu và dừng trước khi kết nối.

File dùng `KEY=VALUE`, có thể bao giá trị bằng cặp nháy đơn hoặc kép. Không dùng comment cuối dòng, không khai triển biến hay thực thi câu lệnh. Mật khẩu cho SQL*Plus phải là ASCII và không chứa dấu nháy kép hoặc `&`; đường dẫn dùng ổ đĩa Windows tuyệt đối, chữ Latin không dấu, số, khoảng trắng, dấu chấm, `_` và `-`. Dung lượng dùng số nguyên dương kèm K/M/G. Điều kiện mật khẩu của profile Oracle vẫn được áp dụng khi thực thi.

## 3. Luồng chạy từ .env

### Khởi tạo và nạp dữ liệu

```powershell
python scripts/run_database.py install --check-config
python scripts/run_database.py install
python scripts/run_database.py seed
python scripts/run_database.py verify
```

`--check-config` chỉ kiểm tra giá trị và đường dẫn client; không kết nối database và không kiểm tra cú pháp SQL bằng Oracle. Mỗi lệnh thực thi mở SQL*Plus, nạp thông tin qua stdin, gọi đúng file SQL rồi thoát. Mật khẩu không nằm trong tham số tiến trình hoặc file SQL sinh ra; đầu ra được che các giá trị mật khẩu đã cấu hình.

Chạy install trên PDB thử nghiệm mới, không chạy lại trên cấu trúc có sẵn. DDL tự commit; rollback không xóa được đối tượng đã tạo khi cài đặt lỗi. Sau khi sửa lỗi cần chuẩn bị môi trường phù hợp trước khi chạy lại. Nếu dùng SQL Developer để xem/chạy từng phần, vẫn phải kết nối đúng PDB; SQL Developer không tự đọc `.env`. Luồng có cấu hình tập trung là bộ chạy Python ở trên, không chạy `install.sql` trực tiếp bằng F5.

### Kiểm tra instance và cấu hình FRA

```powershell
python scripts/run_database.py preflight
python scripts/run_database.py configure-fra --check-config
python scripts/run_database.py configure-fra
```

Hai action này dùng xác thực hệ điều hành `CONNECT / AS SYSDBA` trên máy chủ Oracle, theo `ORACLE_SID`; không dùng tài khoản quản trị PDB. `configure-fra` thay đổi cấu hình instance, yêu cầu SPFILE và thư mục tồn tại. Không tự dừng database hoặc tự bật ARCHIVELOG; thao tác đó cần thời gian bảo trì theo [hướng dẫn backup](backup-recovery.md).

### Backup và recovery

```powershell
.\backup\run-backup.ps1 -Mode configure -CheckSyntax
.\backup\run-backup.ps1 -Mode configure
.\backup\run-backup.ps1 -Mode level0
.\backup\run-backup.ps1 -Mode level1
.\backup\run-backup.ps1 -Mode archivelog
.\backup\run-backup.ps1 -Mode verify

python scripts/run_recovery.py spfile
python scripts/run_recovery.py database
python scripts/run_recovery.py datafile
```

Mỗi mode là một thao tác riêng. Các lệnh recovery mặc định **chỉ CHECKSYNTAX**; thêm `--execute` mới phục hồi database/datafile thật. Chỉ dùng khi đã xác minh đúng instance và đủ điều kiện trong hướng dẫn backup. `OPEN RESETLOGS` vẫn là bước thủ công sau recovery thành công, không được tự chạy.

Bộ chạy Python nhận `--env-file`; bộ chạy PowerShell nhận `-EnvFile`. Python dùng file được chọn làm nguồn cấu hình. PowerShell giữ thứ tự ưu tiên **tham số trực tiếp → `.env` → biến môi trường tiến trình**; ưu tiên dùng `.env` trong vận hành để có một nơi quản lý cấu hình.

## 4. Nhiệm vụ các file

| File / thư mục | Nhiệm vụ | Cách sử dụng |
| --- | --- | --- |
| `.env` / `.env.example` | Cấu hình riêng / mẫu cấu hình | Điền thông tin tại đây |
| `scripts/run_database.py` | Đọc .env, kiểm tra đầu vào, chạy SQL*Plus | Điểm chạy install/seed/verify/preflight/FRA |
| `scripts/project_config.py` | Parser .env và kiểm tra giá trị cho Python | Module nội bộ |
| `scripts/read-env.ps1` | Parser .env cho PowerShell | Module nội bộ |
| `sql/install.sql` | Điều phối khởi tạo theo thứ tự phụ thuộc | Được run_database.py gọi |
| `sql/setup/01_tablespaces.sql` | Tạo 5 tablespace, cấu hình đường dẫn/dung lượng | Module install |
| `sql/setup/02_users.sql` | Tạo 4 user, mật khẩu, quota và grants | Module install |
| `sql/schema/01_core.sql` | 9 bảng danh mục, tồn kho và ràng buộc | Module install |
| `sql/schema/02_sales.sql` | 3 bảng bán hàng và ràng buộc | Module install |
| `sql/schema/03_purchasing.sql` | 3 bảng nhập hàng và ràng buộc | Module install |
| `sql/schema/04_shipping.sql` | 2 bảng giao hàng và ràng buộc | Module install |
| `sql/schema/05_indexes.sql` | 10 index bổ sung | Module install |
| `sql/triggers/01_core.sql` | 5 sequence/trigger cho danh mục | Module install |
| `sql/triggers/02_sales.sql` | 1 sequence/trigger cho hóa đơn bán | Module install |
| `sql/triggers/03_purchasing.sql` | 2 sequence/trigger cho nhập hàng | Module install |
| `sql/triggers/04_shipping.sql` | 2 sequence/trigger cho giao hàng | Module install |
| `sql/seed.sql` | Điều phối nạp dữ liệu rồi COMMIT | Được run_database.py gọi |
| `sql/data/01_core.sql` đến `04_shipping.sql` | 285 INSERT theo bốn nghiệp vụ | Module seed; giữ nguyên giá trị dữ liệu |
| `sql/verify.sql` | Kiểm tra INVALID và số dòng kỳ vọng của 17 bảng | Chỉ so số dòng khi bộ seed chưa thay đổi |
| `backup/sql/preflight.sql` | Đọc DBID, ARCHIVELOG, FRA và datafile | Action preflight |
| `backup/sql/configure_fra.sql` | Đặt thư mục và dung lượng FRA từ .env | Action configure-fra |
| `backup/run-backup.ps1` | Chạy RMAN và ghi log riêng | Điểm chạy backup |
| `backup/rman/configure.rman` | Autobackup, recovery window, thiết bị | Mode configure |
| `backup/rman/level0.rman`, `level1.rman` | Backup database Level 0/1 kèm archivelog | Mode tương ứng |
| `backup/rman/archivelog.rman` | Backup archived redo logs | Mode archivelog |
| `backup/rman/verify.rman` | LIST/REPORT và RESTORE VALIDATE | Mode verify |
| `scripts/run_recovery.py` | Lấy thông số phục hồi từ .env; mặc định chỉ parse | Điểm kiểm tra/phục hồi RMAN |
| `backup/recovery/restore_spfile.rman` | Khôi phục SPFILE trước khi phục hồi database khi cần | Module recovery spfile |
| `backup/recovery/restore_database.rman` | Restore controlfile rồi database, recover | Module recovery database |
| `backup/recovery/restore_datafile.rman` | Offline, restore, recover, online file nghiệp vụ | Module recovery datafile |
| `examples/concurrency/session2.sql` | Thực hành lost update và khóa dòng | Chạy từng bước, không nằm trong install |
| `scripts/format_sql.py` | Format SQL thống nhất, không đổi literal | Chạy khi chỉnh SQL |
| `scripts/check_sql.py` | Kiểm tra cấu trúc SQL và định dạng | Kiểm tra tĩnh |
| `scripts/test_config.py` | Kiểm thử cấu hình và bảo vệ mật khẩu | Không kết nối Oracle |

## 5. Quy ước định dạng

UTF-8, newline LF, thụt đầu dòng bằng **4 dấu cách**, không tab, không khoảng trắng cuối dòng. Keyword và identifier không được quote viết hoa; dữ liệu trong chuỗi và tên file giữ nguyên. Tên cột, kiểu dữ liệu và `NOT NULL` được căn thẳng cột trên cả 17 bảng. Kiểu số viết `NUMBER(12,2)`; danh sách cột dùng dấu phẩy kèm một dấu cách.

Tiêu đề lớn dùng ba dòng với dấu `=`; phần nhỏ dùng một dòng gạch ngang:

```sql
-- ============================================================================
-- TBS_BANHANG: BANG VA RANG BUOC NGHIEP VU BAN HANG
-- ============================================================================

-- ----------- HOADONBAN -----------
CREATE TABLE USER_BANHANG.HOADONBAN (
    MAHDB                   VARCHAR2(17)    NOT NULL,
    NGAYMUA                 DATE,
    DATHANHTOAN             NUMBER(12,2)
);
```

Ví dụ trên chỉ minh họa định dạng, không phải toàn bộ bảng. SQL kết thúc bằng `;`; khối PL/SQL cần `/` trên dòng riêng. Không dùng ba dấu nháy kép làm comment SQL.

```powershell
python scripts/format_sql.py
python scripts/format_sql.py --check
python scripts/check_sql.py
python scripts/test_config.py
```

## 6. Phạm vi kiểm tra

Kiểm tra tĩnh xác nhận định dạng, đường dẫn include, ngoặc/chuỗi, số lượng đối tượng, tên bảng/cột tham chiếu, tablespace và 285 INSERT so với các kỳ vọng trong `sql/verify.sql`. Đối chiếu token trước/sau format bảo vệ logic hiện có. Các kiểm tra này **không thay thế compiler Oracle**.

RMAN có chế độ CHECKSYNTAX không kết nối target. SQL/PLSQL cần schema và quyền thực tế để biên dịch đầy đủ trên Oracle; chưa chạy DDL, seed, backup hay restore trên database trong đợt chỉnh sửa này. Các trường mật khẩu/dịch vụ còn trống phải được điền trước khi kiểm thử tích hợp.

Kết quả đợt kiểm tra: 21 file SQL đúng quy ước; 17 bảng, 10 sequence, 10 trigger và 285 INSERT; 7 kiểm thử cấu hình đạt; 8 file RMAN qua CHECKSYNTAX trên RMAN 19.3. SQL*Plus đã được thử truyền DEFINE bằng dữ liệu giả khi chưa kết nối database.

## 7. Module PL/SQL nghiệp vụ

Module được cài riêng sau seed bằng `python scripts/run_database.py plsql`. Xem [danh sách function/procedure/trigger, đầu vào và kiểm thử](plsql.md).

- `sql/install_plsql.sql`: cấp quyền, tạo đối tượng, kiểm tra compilation rồi bật trigger.
- `sql/plsql/functions/`: DOANHTHUNGAY và TONGCK.
- `sql/plsql/procedures/`: 8 nghiệp vụ báo cáo/tra cứu.
- `sql/plsql/business_triggers/`: CAPNHAT và UPCOD.
- `sql/plsql/verify.sql`, `demo.sql`, `smoke_test.sql`: kiểm tra runtime, ví dụ chỉ đọc và kiểm thử có rollback.

Các biến `PLSQL_BRANCH_ID`, `PLSQL_REPORT_DATE`, `PLSQL_STOCK_THRESHOLD`, `PLSQL_SHIPPING_STATUS`, `PLSQL_CUSTOMER_PHONE` trong `.env` chỉ bắt buộc cho action `plsql-demo`; cài module không cần những biến này. Các số lượng và kết quả kiểm tra ở mục 6 mô tả đợt format trước khi thêm module; kiểm tra hiện tại tính thêm 2 function, 8 procedure và 2 trigger nghiệp vụ.
