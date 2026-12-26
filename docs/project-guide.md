# Cấu hình và trách nhiệm các file

Cấu hình môi trường được đặt trong `.env` ở thư mục gốc. File này không được Git theo dõi; `.env.example` là mẫu công khai. Không sửa SQL để thay hostname, mật khẩu hoặc đường dẫn datafile. Giới hạn quyền đọc `.env` vì file chứa mật khẩu dạng văn bản.

`ORACLE_SID` chỉ instance/CDB; `ORACLE_SERVICE_NAME` chỉ dịch vụ PDB chứa Hygge. Dùng các bộ chạy bên dưới để nạp cấu hình; mở trực tiếp file bằng SQL Developer không tự đọc `.env`.

## Cấu hình cần điền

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

## Điểm chạy chính

| Lệnh | File được chạy | Tác động |
| --- | --- | --- |
| `python scripts/run_database.py install` | `sql/install.sql` | Tạo tablespace, user, bảng, index và bộ sinh mã |
| `python scripts/run_database.py seed` | `sql/seed.sql` | Nạp dữ liệu mẫu và COMMIT |
| `python scripts/run_database.py verify` | `sql/checks/verify_seed.sql` | Đọc trạng thái đối tượng và đếm dữ liệu mẫu |
| `python scripts/run_database.py plsql` | `sql/install_plsql.sql` | Tạo routine, kiểm tra biên dịch rồi bật trigger nghiệp vụ |
| `python scripts/run_database.py plsql-verify` | `sql/checks/verify_plsql.sql` | Kiểm tra VALID và hiển thị trạng thái trigger |
| `python scripts/run_database.py plsql-demo` | `examples/plsql_reports.sql` | Gọi 10 nghiệp vụ chỉ đọc |
| `python scripts/run_database.py plsql-test` | `tests/sql/plsql_smoke.sql` | Tạo dữ liệu TEST*, kiểm thử rồi rollback |
| `python scripts/run_database.py preflight` | `backup/sql/preflight.sql` | Đọc thông tin instance bằng SYSDBA |
| `python scripts/run_database.py configure-fra` | `backup/sql/configure_fra.sql` | Thay cấu hình FRA bằng SYSDBA |

Thêm `--check-config` để chỉ kiểm tra đầu vào và đường dẫn client, không kết nối Oracle. Thêm `--env-file` để chọn file cấu hình khác.

Với PDB mới, chạy **install → seed → verify → plsql → plsql-verify**. Nếu đã có cấu trúc và dữ liệu, chỉ cài/kiểm tra PL/SQL khi cần. Không nạp lại seed sau khi bật trigger tồn kho/COD. Các script cài đặt là DDL có auto-commit, không hỗ trợ rollback toàn bộ hoặc chạy lặp trên cấu trúc đã tồn tại.

## Module cấu trúc và dữ liệu

Các file trong bảng này được gọi bởi script điều phối, không chạy lẫn thứ tự.

| File | Nhiệm vụ | Được gọi bởi |
| --- | --- | --- |
| `sql/setup/01_tablespaces.sql` | Tạo TBS_CORE, TBS_BANHANG, TBS_NHAPHANG, TBS_GIAOHANG, TBS_INDEX | install |
| `sql/setup/02_users.sql` | Tạo 4 schema, mật khẩu, quota và grants | install |
| `sql/schema/01_core.sql` | 9 bảng danh mục và tồn kho, cùng khóa/ràng buộc | install |
| `sql/schema/02_sales.sql` | 3 bảng bán hàng và ràng buộc liên schema | install |
| `sql/schema/03_purchasing.sql` | 3 bảng nhập hàng và ràng buộc liên schema | install |
| `sql/schema/04_shipping.sql` | 2 bảng giao hàng và ràng buộc liên schema | install |
| `sql/schema/05_indexes.sql` | 10 index bổ sung | install |
| `sql/id_generation/01_core.sql` | 5 sequence và trigger sinh mã danh mục | install |
| `sql/id_generation/02_sales.sql` | Sequence và trigger sinh mã hóa đơn bán | install |
| `sql/id_generation/03_purchasing.sql` | 2 sequence và trigger sinh mã nhập hàng | install |
| `sql/id_generation/04_shipping.sql` | 2 sequence và trigger sinh mã giao hàng | install |
| `sql/data/01_core.sql` | Dữ liệu danh mục và tồn kho | seed |
| `sql/data/02_sales.sql` | Dữ liệu bán hàng | seed |
| `sql/data/03_purchasing.sql` | Dữ liệu nhập hàng | seed |
| `sql/data/04_shipping.sql` | Dữ liệu giao hàng | seed |

## Module PL/SQL

| File | Nhiệm vụ |
| --- | --- |
| `sql/plsql/01_grants.sql` | Cấp quyền đối tượng trực tiếp để PL/SQL liên schema hoạt động |
| `functions/doanhthungay.sql` | Tính doanh thu ngày của chi nhánh |
| `functions/tongck.sql` | Tính tổng chiết khấu ngày |
| `procedures/timkiem.sql` | Tra cứu vận đơn theo trạng thái |
| `procedures/hangchay.sql` | Tìm mặt hàng bán nhiều nhất trong ngày |
| `procedures/kiemhang.sql` | Liệt kê mặt hàng chạm ngưỡng tồn kho |
| `procedures/sohang.sql` | Thống kê số lượng bán theo mặt hàng/ngày |
| `procedures/ttdh.sql` | Tra cứu vận đơn theo số điện thoại khách |
| `procedures/cuoingay.sql` | Đọc tồn kho hiện tại của chi nhánh |
| `procedures/giao.sql` | Liệt kê vận đơn có hạn giao trong 24 giờ tới |
| `procedures/giam.sql` | Liệt kê mặt hàng đang giảm giá |
| `business_triggers/capnhat.sql` | Điều chỉnh tồn kho khi thay đổi chi tiết hóa đơn bán |
| `business_triggers/upcod.sql` | Tính COD khi thêm phiếu vận đơn |

Các đường dẫn `functions/`, `procedures/`, `business_triggers/` đều nằm trong `sql/plsql/`. `sql/install_plsql.sql` gọi các file này; ví dụ và kiểm thử được đặt ngoài thư mục nghiệp vụ. Xem [cách dùng PL/SQL](plsql.md) để biết tham số, công thức và điều kiện vận hành.

Demo dùng thêm các biến `.env`: `PLSQL_BRANCH_ID`, `PLSQL_REPORT_DATE`, `PLSQL_STOCK_THRESHOLD`, `PLSQL_SHIPPING_STATUS`, `PLSQL_CUSTOMER_PHONE`. Ngày dùng DD-MM-YYYY; số điện thoại dùng 0000-000-000. Không cần các biến này khi chỉ cài module.

## Backup và recovery

| File | Nhiệm vụ | Điểm chạy |
| --- | --- | --- |
| `backup/run-backup.ps1` | Đọc cấu hình, gọi RMAN và ghi log | PowerShell với `-Mode` |
| `backup/rman/configure.rman` | Thiết lập thiết bị, controlfile autobackup và recovery window | Mode configure |
| `backup/rman/level0.rman` | Backup nền Level 0 kèm archivelog | Mode level0 |
| `backup/rman/level1.rman` | Backup differential Level 1 kèm archivelog | Mode level1 |
| `backup/rman/archivelog.rman` | Backup archived redo logs | Mode archivelog |
| `backup/rman/verify.rman` | Liệt kê, báo obsolete và RESTORE VALIDATE | Mode verify |
| `backup/recovery/restore_spfile.rman` | Phục hồi SPFILE khi cần | run_recovery.py spfile |
| `backup/recovery/restore_database.rman` | Phục hồi controlfile, database và recover | run_recovery.py database |
| `backup/recovery/restore_datafile.rman` | Offline/restore/recover/online một datafile nghiệp vụ | run_recovery.py datafile |

```powershell
.\backup\run-backup.ps1 -Mode configure -CheckSyntax
python scripts/run_recovery.py database
```

Hai lệnh trên chỉ kiểm tra cú pháp RMAN. Backup thực tế dùng mode tương ứng không có `-CheckSyntax`. Recovery chỉ thực thi khi thêm `--execute`. Cần đọc [quy trình phục hồi](backup-recovery.md) và chuẩn bị đúng instance trước khi thực thi.

## Công cụ phát triển và kiểm thử

| File | Nhiệm vụ |
| --- | --- |
| `scripts/run_database.py` | Điểm chạy SQL*Plus; xác thực .env, truyền đầu vào và che mật khẩu trong output |
| `scripts/run_recovery.py` | Điểm chạy recovery RMAN, mặc định CHECKSYNTAX |
| `scripts/project_config.py` | Hàm đọc/kiểm tra .env dùng chung cho Python |
| `scripts/read-env.ps1` | Hàm đọc .env dùng bởi bộ chạy backup PowerShell |
| `scripts/format_sql.py` | Chuẩn hóa định dạng hoặc kiểm tra bằng `--check` |
| `scripts/check_sql.py` | Kiểm tra cấu trúc, định dạng, include và phát hiện SQL không được gọi |
| `tests/test_config.py` | Kiểm thử đầu vào, escape, mật khẩu và lựa chọn action |
| `tests/sql/plsql_smoke.sql` | Kiểm thử nghiệp vụ trên Oracle, tự rollback fixture |
| `.editorconfig` | Quy tắc dấu cách, encoding và newline cho editor |
| `.gitattributes` | Quy tắc newline khi lưu vào Git |
| `.gitignore` | Bỏ qua cấu hình riêng và file dữ liệu/backup/log |

```powershell
python scripts/format_sql.py --check
python scripts/check_sql.py
python -m unittest discover -s tests -v
```

SQL dùng UTF-8, LF, 4 dấu cách; tên cột và kiểu dữ liệu căn thẳng. Tiêu đề lớn dùng khung `=`, phần nhỏ dùng gạch ngang. Comment đầu file chỉ mô tả nhiệm vụ. `.env` không được in ra hoặc đưa vào Git.

## Điều kiện và giới hạn

- Kiểm tra `verify` đếm dữ liệu theo bộ seed, không áp dụng số dòng đó cho database đã phát sinh giao dịch.
- `plsql-verify` kiểm tra biên dịch và hiển thị trạng thái trigger; `plsql-test` còn yêu cầu cả hai trigger nghiệp vụ đã ENABLED.
- Một số khóa ngoại có ON DELETE SET NULL trên cột NOT NULL hoặc thuộc khóa chính: xóa bản ghi cha đang được dùng có thể thất bại. Cần thống nhất quy tắc xóa trước khi thay đổi nghiệp vụ.
- Quyền CONNECT/RESOURCE WITH ADMIN OPTION phù hợp phạm vi thực hành hiện tại; chưa triển khai mô hình phân quyền tối thiểu cho môi trường vận hành.
- Trigger tồn kho suy ra chi nhánh từ nhân viên trên hóa đơn; COD chỉ tự tính khi INSERT phiếu. Các giới hạn chi tiết nằm trong tài liệu PL/SQL.
- Kiểm tra tĩnh không biên dịch SQL/PLSQL bằng Oracle. Chưa chạy DDL, smoke test hoặc phục hồi trên database thực tế trong đợt dọn cấu trúc này.
