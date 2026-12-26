# Hygge Oracle Database

Cơ sở dữ liệu quản lý chuỗi siêu thị, bao quát hàng hóa, tồn kho theo chi nhánh, nhập hàng, bán hàng và giao vận. Dự án tập trung vào thiết kế dữ liệu quan hệ, lập trình PL/SQL và quản trị Oracle Database.

**Công nghệ:** Oracle Database 19c · SQL · PL/SQL · RMAN · Oracle SQL Developer

## Điểm nổi bật

- **17 bảng trong 4 schema**, tổ chức trên 5 tablespace; có khóa chính, khóa ngoại, ràng buộc dữ liệu và index.
- **285 bản ghi mẫu**, 10 sequence và 10 trigger tự sinh mã.
- **2 function, 8 procedure và 2 trigger nghiệp vụ**: báo cáo doanh thu, tra cứu đơn hàng, cập nhật tồn kho và tính tiền COD.
- Báo cáo tồn kho, bán hàng, khách hàng, nhà cung cấp và hiệu quả giao vận.
- Mô phỏng Lost Update trên hai session và xử lý bằng khóa dòng; bổ sung ARCHIVELOG, RMAN và Flashback Drop.

## Cấu trúc dự án

| Thư mục | Nội dung |
| --- | --- |
| `docs/` | ERD và bản thiết kế cơ sở dữ liệu dạng PDF |
| `sql/` | 7 file tạo tablespace, user, bảng, quyền, index, sequence và dữ liệu mẫu |
| `plsql/` | Trigger sinh mã, function, procedure và trigger nghiệp vụ |
| `reports/` | Truy vấn tồn kho theo chi nhánh và báo cáo kinh doanh |
| `transactions/` | Hai session minh họa tranh chấp cập nhật và khóa dòng |
| `administration/` | ARCHIVELOG, sao lưu/phục hồi RMAN và Flashback Drop |
| `screenshots/` | Sơ đồ thiết kế và ảnh kết quả minh họa |

## Thiết kế và minh họa

[Bản thiết kế database](docs/database-design.pdf) · [ERD](docs/erd.png) · [Sơ đồ quan hệ](screenshots/database_schema.png) · [Báo cáo tồn kho](screenshots/inventory_report.png) · [Kết quả trigger](screenshots/trigger_execution.png)

Các hình mô tả thiết kế và kết quả minh họa; cấu trúc triển khai hiện tại được trình bày trong các file SQL và bản PDF.

## Ghi chú kỹ thuật

Thứ tự khởi tạo: SQL **01–06** → **auto_id_triggers** → SQL **07** → **functions** → **procedures** → **business_triggers**. File 04 cấp quyền và bổ sung khóa ngoại sau khi các bảng đã tồn tại. Các file quản trị và giao dịch là kịch bản riêng, không thuộc luồng khởi tạo.

Đường dẫn datafile và mật khẩu được nhập tại file SQL tương ứng; tham số backup được mô tả trong thư mục RMAN. `.env` cục bộ không được đưa lên Git và không được SQL*Plus tự động đọc. Repository không bao gồm bộ chạy Python/PowerShell.

Mã đã được rà soát tĩnh; cần biên dịch và kiểm thử tích hợp trên Oracle trước khi sử dụng thực tế.
