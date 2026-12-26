## 1. Phạm vi và lịch sao lưu

| Loại                             | Lịch trong báo cáo                       | Mục đích                                                | Script                                            |
| -------------------------------- | ---------------------------------------- | ------------------------------------------------------- | ------------------------------------------------- |
| Incremental Level 0              | Chủ nhật hằng tuần                       | Bản nền cho chuỗi incremental                           | [level0.rman](../backup/rman/level0.rman)         |
| Incremental Level 1 differential | Thứ Hai–Thứ Bảy                          | Các block thay đổi từ lần Level 0 hoặc Level 1 gần nhất | [level1.rman](../backup/rman/level1.rman)         |
| Archived redo logs               | 02:00, 06:00, 10:00, 14:00, 18:00, 22:00 | Lưu các redo đã archive phục vụ recovery                | [archivelog.rman](../backup/rman/archivelog.rman) |

Chính sách RMAN dùng `RECOVERY WINDOW OF 7 DAYS` và bật controlfile autobackup. Level 0 và Level 1 kèm `PLUS ARCHIVELOG`; job archivelog riêng ép log switch trước khi backup.

**Phạm vi backup là toàn bộ database.** Với kiến trúc multitenant, kết nối RMAN vào **CDB root** sẽ sao lưu CDB cùng các PDB, không chỉ bốn schema Hygge. `ORACLE_SID` là SID của instance, không phải tên dịch vụ PDB trong lệnh CONNECT của phần cài đặt. Muốn chỉ backup PDB cần thiết kế lại phạm vi lệnh theo môi trường.

Lịch 4 giờ là tần suất chạy job, không phải cam kết RPO: khả năng phục hồi còn phụ thuộc job thành công, redo còn tồn tại, nơi lưu bản sao và tình trạng thiết bị. Chưa có số đo RTO/RPO của bản triển khai này.

## 2. Chuẩn bị môi trường

Thực hiện trên máy chủ Oracle thử nghiệm bằng tài khoản hệ điều hành có quyền xác thực Oracle phù hợp cho `rman target /`. Các bước cấu hình instance dùng SYSDBA. Chuẩn bị Oracle Home, SID đúng, đủ dung lượng và thư mục backup trên thiết bị tách khỏi nơi chứa datafile nếu có thể.

Điền `ORACLE_HOME`, `ORACLE_SID`, `BACKUP_DIRECTORY` và `RMAN_RETENTION_DAYS` trong `.env`. Dùng [bảng cấu hình chung](project-guide.md) để kiểm tra định dạng và các nhóm tham số cần thiết. Tạo trước thư mục backup tại đường dẫn đã chọn; tài khoản dịch vụ Oracle cần quyền ghi backup, tài khoản chạy job cần ghi log.

### Kiểm tra trạng thái

Từ thư mục gốc repository, chạy bằng tài khoản hệ điều hành có quyền SYSDBA:

```powershell
python scripts/run_database.py preflight
```

Bộ chạy dùng `ORACLE_HOME` và `ORACLE_SID` trong `.env`, kết nối tại root/non-CDB bằng xác thực hệ điều hành.

Lưu DBID, đường dẫn controlfile, trạng thái SPFILE, ARCHIVELOG và danh sách datafile ở nơi ngoài database. Các thông tin này cần cho khôi phục khi mất controlfile. Với CDB, kiểm tra `CON_ID` để xác định đúng PDB của Hygge.

Nếu database chưa ở ARCHIVELOG, thực hiện trong thời gian bảo trì được sắp xếp trước vì các lệnh sau dừng toàn instance:

```sql
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ARCHIVE LOG LIST;
```

Kiểm tra lại trạng thái PDB sau khi mở CDB. Nếu cần mở PDB Hygge, dùng tên PDB thực tế. Không gọi các lệnh bảo trì này từ job backup định kỳ.

Báo cáo dùng Fast Recovery Area 10 GB. Đặt `ORACLE_FRA_DIRECTORY` và `ORACLE_FRA_SIZE` trong `.env`, điều chỉnh theo tốc độ phát sinh redo và thời gian giữ bản sao. Sau khi thư mục đã tồn tại:

```powershell
python scripts/run_database.py configure-fra --check-config
python scripts/run_database.py configure-fra
```

`SCOPE=BOTH` yêu cầu instance dùng SPFILE. Backup trong repository có `FORMAT` tới thư mục riêng nên không nằm trong FRA; vẫn phải quản lý dung lượng của cả hai nơi. Kiểm tra `SHOW PARAMETER control_files` và `V$LOGFILE` để đánh giá bố trí nhiều bản controlfile/redo trên các thiết bị; script preflight chỉ kiểm tra, không tự cấu hình multiplexing.

## 3. Cấu hình và chạy backup

Có thể cấu hình `ORACLE_HOME`, `ORACLE_SID`, `BACKUP_DIRECTORY` và `RMAN_RETENTION_DAYS` trong `.env` theo [hướng dẫn cấu hình](project-guide.md). Wrapper tự đọc file này; các tham số truyền trực tiếp sẽ ghi đè giá trị tương ứng. Ví dụ khi đã điền `.env`, dùng `.\backup\run-backup.ps1 -Mode configure`. Mặc định giữ recovery window 7 ngày như báo cáo; thay giá trị cần chạy lại mode `configure` để áp dụng.

Từ thư mục gốc repository, chạy cấu hình RMAN một lần:

```powershell
.\backup\run-backup.ps1 -Mode configure
```

Script [configure.rman](../backup/rman/configure.rman) bật controlfile autobackup, backup optimization, thiết bị DISK và recovery window 7 ngày. Autobackup chứa SPFILE khi instance đang dùng SPFILE; nếu dùng PFILE cần lưu riêng file cấu hình đó.

Chạy một bản Level 0 trước khi bắt đầu lịch incremental:

```powershell
.\backup\run-backup.ps1 -Mode level0
.\backup\run-backup.ps1 -Mode level1
.\backup\run-backup.ps1 -Mode archivelog
```

Mỗi lệnh trên là một job riêng; dùng mode tương ứng với lịch, không cần chạy cả ba trong mỗi lần. Wrapper tạo command file đã thay đường dẫn và log trong `<BACKUP_DIRECTORY>/logs`, kiểm tra mã thoát RMAN và trả lỗi nếu job thất bại. Không lưu mật khẩu vào script.

Để chỉ kiểm tra cú pháp, thêm `-CheckSyntax`. Chế độ này không kết nối database, không backup và không thay đổi cấu hình Oracle; vẫn ghi command file và log cục bộ:

```powershell
.\backup\run-backup.ps1 -Mode level0 -CheckSyntax
```

### Windows Task Scheduler

Tạo ba task trên máy chủ Oracle, với tài khoản đã thử thành công `rman target /`:

| Task             | Trigger                                     | Mode         |
| ---------------- | ------------------------------------------- | ------------ |
| Hygge-Level0     | Weekly, Sunday; giờ ngoài cao điểm          | `level0`     |
| Hygge-Level1     | Weekly, Monday–Saturday; giờ ngoài cao điểm | `level1`     |
| Hygge-Archivelog | Daily, sáu trigger tại các giờ trong mục 1  | `archivelog` |

Ví dụ Action cho Level 0:

```text
Program/script: powershell.exe
Arguments: -NoProfile -NonInteractive -File "E:\h1eesu\Hygge OracleDB\backup\run-backup.ps1" -Mode level0
Start in: E:\h1eesu\Hygge OracleDB
```

Thay đường dẫn checkout theo máy thật; hai task còn lại đổi `-Mode`. SID, Oracle Home và thư mục backup được đọc từ `.env`, cho phép chạy khi không đăng nhập theo cấu hình quản trị của máy và chọn **Do not start a new instance** khi task còn chạy. Sắp thời điểm Level 0/1 tránh trùng job archivelog; tùy chọn trên chỉ ngăn trùng trong cùng một task, không khóa chéo ba task. Kiểm tra History, Last Run Result và log sau lần chạy đầu. Repository không tự đăng ký task trên máy.

## 4. Kiểm tra và quản lý bản sao

Sau khi có backup, chạy:

```powershell
.\backup\run-backup.ps1 -Mode verify
```

[verify.rman](../backup/rman/verify.rman) liệt kê backup, báo cáo bản obsolete và đọc bản sao bằng `RESTORE ... VALIDATE`. Đây không phải một lần khôi phục thực tế; vẫn cần diễn tập restore trên môi trường cách ly.

Bản gốc có `DELETE INPUT` và `DELETE NOPROMPT`. Các job mới giữ lại archivelog và backup để việc dọn dẹp được thực hiện riêng sau khi kiểm tra chuỗi phục hồi. Vì vậy cần theo dõi dung lượng thường xuyên. Có thể xem xét thủ công trong RMAN:

```text
CROSSCHECK BACKUP;
CROSSCHECK ARCHIVELOG ALL;
REPORT OBSOLETE;
LIST EXPIRED BACKUP;
```

Chỉ dọn sau khi xác nhận đúng nơi lưu và các bản sao cần thiết. Recovery window 7 ngày **không đồng nghĩa xóa mọi file cũ hơn 7 ngày**: bản Level 0 cũ hơn vẫn có thể cần để phục hồi trong cửa sổ đó. Lưu thêm bản sao trên thiết bị hoặc vị trí độc lập; backup trên cùng ổ với database không bảo vệ được khi mất cả ổ.

## 5. Các tình huống phục hồi

Các mẫu dưới đây dành cho diễn tập hoặc xử lý sự cố đã xác định. Chúng không được wrapper backup hoặc `sql/install.sql` gọi tự động. Không tạo sự cố bằng cách xóa datafile hoặc DROP bảng trên database đang dùng.

### 5.1. Mất controlfile và datafile

Mẫu [restore_database.rman](../backup/recovery/restore_database.rman) yêu cầu instance đã dừng, có PFILE/SPFILE dùng được, DBID đúng, bản controlfile backup đúng và đầy đủ backup/redo cần thiết. Đường dẫn datafile ban đầu phải có thể ghi lại; nếu chuyển máy hoặc đổi đường dẫn cần kế hoạch `SET NEWNAME`/`SWITCH` riêng.

Đặt `RECOVERY_DBID` và `RECOVERY_CONTROLFILE_BACKUP` trong `.env` theo DBID và backup piece thực tế. Nếu mất cả SPFILE và backup chứa SPFILE, kiểm tra mẫu rồi phục hồi trước:

```powershell
python scripts/run_recovery.py spfile
# Chỉ khi đã xác minh điều kiện phục hồi:
python scripts/run_recovery.py spfile --execute
```

Mẫu SPFILE khởi động NOMOUNT bằng tham số tạm khi không có SPFILE mặc định, restore rồi dừng instance. Trường hợp dùng PFILE bootstrap hoặc vị trí SPFILE khác cần chuẩn bị theo môi trường trước khi thực hiện. Không dùng mẫu này trên instance đang hoạt động bình thường.

Khi PFILE/SPFILE đã sẵn sàng và instance đang dừng:

```powershell
python scripts/run_recovery.py database
# Chỉ khi đã xác minh điều kiện phục hồi:
python scripts/run_recovery.py database --execute
```

Lệnh không có `--execute` chỉ chạy RMAN CHECKSYNTAX, không kết nối target. Các giá trị phục hồi được lấy từ `.env`, không sửa trực tiếp mẫu RMAN.

Mẫu thực hiện NOMOUNT → restore controlfile → MOUNT → restore database → recover database. Nếu backup mới chưa có trong controlfile vừa phục hồi, catalog lại thư mục backup thích hợp sau bước MOUNT, trước RESTORE; khi đó chạy từng lệnh trong mẫu theo tình trạng thực tế.

Chỉ sau khi recovery hoàn tất đúng mục tiêu, thực hiện riêng:

```text
ALTER DATABASE OPEN RESETLOGS;
```

Nếu thiếu redo và recovery báo lỗi, dừng để xác định điểm khôi phục khả dụng; không bỏ qua lỗi để mở RESETLOGS. Khi mở lại thành công, kiểm tra PDB, đối tượng, dữ liệu nghiệp vụ và tạo backup Level 0 mới. Bản mẫu không bao quát phục hồi toàn bộ hệ điều hành, Oracle Home, wallet hay chuyển đổi nền tảng.

### 5.2. Mất datafile bán hàng

Tên tablespace trong mã hiện tại là **`TBS_BANHANG`**, bảng hóa đơn là **`USER_BANHANG.HOADONBAN`**. Không dùng tên `BANHANG_TBS01.DBF` hoặc `USER_CORE.HOADONBAN` trong ví dụ của báo cáo.

Lấy `FILE_ID`, `CON_ID`, `FILE_NAME` từ kết quả preflight tại CDB root; xác định file thuộc đúng PDB và tablespace. Điền số datafile tuyệt đối vào `RECOVERY_DATAFILE_ID` trong `.env`, không dùng `RELATIVE_FNO`.

```powershell
python scripts/run_recovery.py datafile
# Chỉ khi đã xác minh đúng file cần phục hồi:
python scripts/run_recovery.py datafile --execute
```

Mẫu đưa file OFFLINE, RESTORE, RECOVER rồi ONLINE. Điều kiện: ARCHIVELOG, bản backup và redo đầy đủ, đường dẫn đích hoạt động. Đây là mẫu cho datafile nghiệp vụ; không áp dụng quy trình này cho SYSTEM, SYSAUX hoặc UNDO. Nếu lỗi giữa chừng, file có thể còn OFFLINE; kiểm tra log trước khi tiếp tục.

### 5.3. Khôi phục bảng khách hàng bằng Flashback Drop

Đây là tính năng recycle bin của Oracle, không phải khôi phục từ RMAN. Kết nối SQL Developer/SQL\*Plus bằng tài khoản quản trị vào **PDB chứa Hygge**. Kiểm tra bản bị DROP:

```sql
SELECT OWNER, OBJECT_NAME, ORIGINAL_NAME, TYPE, DROPTIME
FROM DBA_RECYCLEBIN
WHERE OWNER = 'USER_CORE' AND ORIGINAL_NAME = 'KHACHHANG'
ORDER BY DROPTIME DESC;
```

Nếu đúng bản cần lấy lại vẫn ở recycle bin và chưa có bảng cùng tên:

```sql
FLASHBACK TABLE USER_CORE.KHACHHANG TO BEFORE DROP;
```

Nếu có nhiều bản hoặc tên đã được dùng, chọn đúng tên `BIN$...` và quyết định tên khôi phục trước khi chạy. Flashback Drop không dùng được khi bảng bị PURGE hoặc đã mất khỏi recycle bin.

**Khóa ngoại cần được kiểm tra và tạo lại.** `TO BEFORE DROP` không khôi phục referential constraints; `DROP ... CASCADE CONSTRAINTS` còn làm mất khóa ngoại ở bảng con. Với mô hình hiện tại, kiểm tra `FK_KH_NHOMKH` và `FK_HOADONBAN_KHACHHANG` trong `DBA_CONSTRAINTS`. Chỉ chạy các lệnh ADD tương ứng nếu constraint đã mất:

```sql
GRANT REFERENCES ON USER_CORE.KHACHHANG TO USER_BANHANG;

ALTER TABLE USER_CORE.KHACHHANG
ADD CONSTRAINT FK_KH_NHOMKH FOREIGN KEY (MANHOMKH)
REFERENCES USER_CORE.NHOMKHACH(MANHOMKH) ON DELETE SET NULL;

ALTER TABLE USER_BANHANG.HOADONBAN
ADD CONSTRAINT FK_HOADONBAN_KHACHHANG FOREIGN KEY (MAKH)
REFERENCES USER_CORE.KHACHHANG(MAKH) ON DELETE SET NULL;
```

Kiểm tra dữ liệu mồ côi nếu ADD constraint thất bại, quyền truy cập, index, trigger sinh mã và trạng thái sequence trước khi tiếp tục nghiệp vụ. `sql/verify.sql` chỉ phù hợp kiểm tra số dòng của bộ seed chưa thay đổi, không phải tiêu chí số dòng cho database đã phát sinh giao dịch.

## 6. Điều chỉnh so với báo cáo

- Tách `CONFIGURE` ra file riêng, ngoài `RUN`; thay SID, DBID và đường dẫn cố định bằng tham số hoặc giá trị minh họa.
- Làm rõ Level 1 mặc định là **differential**: có thể cần chuỗi Level 1 trung gian. Chỉ Level 1 **cumulative** mới tính từ Level 0 gần nhất; mẫu không dùng CUMULATIVE.
- Dùng `PLUS ARCHIVELOG` cho job database; bỏ thao tác tự xóa khỏi lịch backup mặc định.
- Dùng PowerShell thay các file BAT phụ thuộc định dạng `%date%`, đồng thời ghi log riêng và kiểm tra mã thoát.
- Thống nhất tên đối tượng với mã SQL, bổ sung OFFLINE trước restore datafile và bước khôi phục SPFILE khi cần.
- Tách `OPEN RESETLOGS` thành bước thủ công sau recovery; bổ sung kiểm tra khóa ngoại sau Flashback Drop.

## 7. Trạng thái và tài liệu đối chiếu

Cả 8 file RMAN đã vượt qua `CHECKSYNTAX` bằng RMAN 19.3 trên máy; các tham số được thay bằng giá trị kiểm tra trước khi parse. Wrapper PowerShell cũng đã chạy ở chế độ kiểm tra với đường dẫn chứa khoảng trắng. Chế độ này không kết nối target; câu SQL bên trong lệnh RMAN chưa được xác minh thực thi.

Các script được chuẩn bị từ báo cáo và đối chiếu tài liệu Oracle. Kiểm tra cú pháp không xác minh quyền truy cập, kết nối, dung lượng, tính đầy đủ của backup hoặc khả năng phục hồi thực tế. Chưa thực thi backup, restore hoặc tạo lịch Task Scheduler trong phiên bổ sung repository.

- [Oracle 19c — Backing Up the Database](https://docs.oracle.com/en/database/oracle/oracle-database/19/bradv/backing-up-database.html): Level 0/1 và backup kèm archivelog.
- [Oracle 19c — RMAN client](https://docs.oracle.com/en/database/oracle/oracle-database/19/bradv/starting-interacting-with-rman-client.html): command file, tham số và CHECKSYNTAX.
- [Oracle 19c — Validating Database Files and Backups](https://docs.oracle.com/en/database/oracle/oracle-database/19/bradv/validating-database-files-backups.html): kiểm tra bản sao bằng RESTORE VALIDATE.
- [Oracle 19c — RESTORE](https://docs.oracle.com/en/database/oracle/oracle-database/19/rcmrf/RESTORE.html): controlfile/SPFILE và điều kiện recovery.
- [Oracle 19c — FLASHBACK TABLE](https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/FLASHBACK-TABLE.html): recycle bin và giới hạn referential constraints.
