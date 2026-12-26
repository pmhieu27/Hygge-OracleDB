# Sao lưu và phục hồi với RMAN

## Mô tả

Thư mục này chứa bộ kịch bản **Oracle RMAN (Recovery Manager)** cấp database phục vụ cấu hình, sao lưu trực tuyến (nén dạng *compressed backupset* ra đĩa) và khôi phục toàn bộ cơ sở dữ liệu.

| File | Mô tả | Tham số RMAN |
| --- | --- | --- |
| `configure.rman` | Cấu hình thiết bị backup mặc định (`DISK`), bật `CONTROLFILE AUTOBACKUP`, bật `BACKUP OPTIMIZATION` và thiết lập chính sách lưu giữ (`RECOVERY WINDOW`) | `&1`: thư mục backup<br>`&2`: số ngày phục hồi (ví dụ: `7`) |
| `backup_level_0.rman` | Sao lưu nền toàn bộ database (`INCREMENTAL LEVEL 0`) kèm `ARCHIVELOG` | `&1`: thư mục backup |
| `backup_level_1.rman` | Sao lưu tăng trưởng khác biệt (`INCREMENTAL LEVEL 1 DIFFERENTIAL`) kèm `ARCHIVELOG` | `&1`: thư mục backup |
| `backup_archivelog.rman` | Chuyển redo log hiện tại (`ALTER SYSTEM ARCHIVE LOG CURRENT`) và sao lưu toàn bộ `ARCHIVELOG` | `&1`: thư mục backup |
| `restore_recovery.rman` | Khôi phục `CONTROLFILE`, mount database, `RESTORE DATABASE` và `RECOVER DATABASE` | `&1`: `DBID` của database<br>`&2`: đường dẫn đầy đủ tới file backup controlfile |

---

## Hướng dẫn sử dụng

### 1. Điều kiện trước khi chạy

- Kết nối RMAN bằng tài khoản có quyền **`SYSBACKUP`** hoặc **`SYSDBA`** tại **CDB root** hoặc **non-CDB**.
- Database phải bật chế độ **`ARCHIVELOG`** để thực hiện sao lưu trực tuyến (có thể bật bằng `../archive_log.sql`).
- Thư mục backup phải **tồn tại sẵn trên máy chủ Oracle** và có quyền ghi.
- Sử dụng dấu gạch chéo xuôi (`/`) cho mọi đường dẫn.
- Giá trị `&1`, `&2` được truyền trực tiếp khi gọi RMAN (các script không đọc từ `.env`).

### 2. Cấu hình ban đầu (chạy 1 lần)

```bash
rman target / @configure.rman "/u01/backup/hygge" 7
```

### 3. Quy trình sao lưu định kỳ

1. **Sao lưu nền Level 0** (bắt buộc có trước khi chạy Level 1):

   ```bash
   rman target / @backup_level_0.rman "/u01/backup/hygge"
   ```

2. **Sao lưu tăng trưởng Level 1 (Differential)** theo chu kỳ giữa các lần Level 0:

   ```bash
   rman target / @backup_level_1.rman "/u01/backup/hygge"
   ```

3. **Sao lưu riêng Archived Redo Log** khi cần bổ sung điểm phục hồi:

   ```bash
   rman target / @backup_archivelog.rman "/u01/backup/hygge"
   ```

> **Lưu ý:** Các kịch bản sao lưu không tự động xóa bản backup cũ hay archived log; quản trị viên cần chủ động rà soát dung lượng và dọn dẹp theo chính sách retention đã cấu hình.

### 4. Khôi phục và phục hồi toàn bộ database

**Điều kiện thực hiện:**

- Chạy trên môi trường đích cô lập, **instance đã dừng**.
- Có sẵn `SPFILE`/`PFILE` hợp lệ, các đường dẫn datafile gốc sẵn sàng và truy cập được đầy đủ các file backup/redo cần thiết.

**Các bước thực hiện:**

1. Chạy kịch bản restore & recovery với `DBID` thực tế và đường dẫn file backup controlfile:

   ```bash
   rman target / @restore_recovery.rman 1234567890 "/u01/backup/hygge/ctl_c-1234567890-20261226-00.bkp"
   ```

2. Sau khi `RECOVER DATABASE` hoàn tất thành công, mở database bằng lệnh thủ công:

   ```sql
   ALTER DATABASE OPEN RESETLOGS;
   ```
