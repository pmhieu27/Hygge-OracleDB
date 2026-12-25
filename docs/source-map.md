# Đối chiếu với file nguồn

Nguồn: `Nhom1Hygge_Chay.sql` (1.429 dòng). File nguồn trên máy được giữ nguyên.

| File | Dòng nguồn |
| --- | --- |
| `sql/setup/01_tablespaces.sql` | 1–67 |
| `sql/setup/02_users.sql` | 68–113 |
| `sql/schema/01_core.sql` | 114–322 |
| `sql/schema/02_sales.sql` | 323–396 |
| `sql/schema/03_purchasing.sql` | 397–472 |
| `sql/schema/04_shipping.sql` | 473–529 |
| `sql/schema/05_indexes.sql` | 530–573 |
| `sql/triggers/01_core.sql` | 574–681 |
| `sql/triggers/02_sales.sql` | 967–992 |
| `sql/triggers/03_purchasing.sql` | 1111–1155 |
| `sql/triggers/04_shipping.sql` | 1287–1330 |
| `sql/data/01_core.sql` | 682–966 |
| `sql/data/02_sales.sql` | 993–1110 |
| `sql/data/03_purchasing.sql` | 1156–1286 |
| `sql/data/04_shipping.sql` | 1331–1392 |
| `examples/concurrency/session2.sql` | 1393–1429 |

## Điều chỉnh khi tách file

- Dùng tham số nhập cho thư mục datafile và bốn mật khẩu; tắt echo/verify khi nhập.
- Bỏ `REUSE` để không tái sử dụng datafile đã tồn tại.
- Bỏ dấu `/` sau SQL đã có `;`; giữ `/` kết thúc trigger PL/SQL.
- Bổ sung `;` cho CHECK số điện thoại đối tác giao hàng và hai SELECT trong dữ liệu CORE.
- Chuyển dòng ghi chú `chạy xong index===` thành comment.
- Gắn schema sở hữu vào 10 index tường minh để không tạo index trong schema quản trị.
- Thiết lập CHAR semantics trong phiên cài đặt để độ dài VARCHAR2 tính theo ký tự tiếng Việt.
- Tạo toàn bộ sequence/trigger trước khi nạp dữ liệu; COMMIT sau khi nạp đủ bốn schema.
- Tách mô phỏng session 2 ra khỏi luồng cài đặt. Không thay đổi dữ liệu INSERT hay logic trigger.

## Giới hạn được giữ từ nguồn

Một số khóa ngoại `ON DELETE SET NULL` nằm trên cột `NOT NULL` hoặc thuộc khóa chính.
Xóa bản ghi cha đang được tham chiếu có thể thất bại; cần chốt quy tắc nghiệp vụ trước khi sửa.
Quyền CONNECT/RESOURCE WITH ADMIN OPTION được giữ từ bài gốc; cấu hình này dành cho bài thực hành.
Sequence bắt đầu từ 1 và dữ liệu tham chiếu các mã được sinh theo thứ tự INSERT; chỉ nạp dữ liệu một lần vào cấu trúc mới.
