# Sao lưu và phục hồi với RMAN

Các kịch bản quản trị cấp database, sử dụng kết nối SYSBACKUP hoặc SYSDBA tại CDB root/non-CDB. Backup online yêu cầu ARCHIVELOG; thư mục backup phải tồn tại trên máy chủ Oracle và có quyền ghi.

| File | Nhiệm vụ | Tham số RMAN |
| --- | --- | --- |
| `configure.rman` | Cấu hình backup disk, controlfile autobackup và retention | `&1`: thư mục backup; `&2`: số ngày phục hồi, ví dụ 7 |
| `backup_level_0.rman` | Bản nền incremental level 0, kèm archived redo | `&1`: thư mục backup |
| `backup_level_1.rman` | Incremental level 1 differential, kèm archived redo | `&1`: thư mục backup |
| `backup_archivelog.rman` | Archive redo hiện tại và sao lưu archived redo | `&1`: thư mục backup |
| `restore_recovery.rman` | Khôi phục controlfile, datafile và áp dụng redo | `&1`: DBID; `&2`: đường dẫn bản backup controlfile |

Tham số là giá trị thay thế của RMAN, không tự đọc từ `.env`. Dùng đường dẫn với dấu `/`. Level 1 cần bản level 0 phù hợp làm nền. Các file không tự xóa backup hay archived log.

Phục hồi trên môi trường cô lập với instance đã dừng, SPFILE/PFILE hợp lệ, đường dẫn datafile sẵn sàng và đầy đủ backup/redo. Việc mở database với RESETLOGS được thực hiện riêng sau khi xác nhận recovery thành công.

Repository chứa kịch bản quản trị, không chứa các bản backup vật lý. Kiểm tra cú pháp RMAN không thay thế thử nghiệm restore thực tế.
