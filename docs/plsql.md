# PL/SQL nghiệp vụ

Module chuyển **mục 4.2.1 và 4.2.2** của báo cáo *Quản lý siêu thị (1).docx* thành 2 function, 8 procedure và 2 trigger phù hợp với schema hiện tại. Mỗi đối tượng có một file riêng, giữ tên nghiệp vụ trong báo cáo để thuận tiện đối chiếu.

## Cài đặt và chạy

Với database mới, thực hiện theo thứ tự:

```powershell
python scripts/run_database.py install
python scripts/run_database.py seed
python scripts/run_database.py verify
python scripts/run_database.py plsql
python scripts/run_database.py plsql-verify
```

Nếu đã có cấu trúc và dữ liệu, chỉ chạy `plsql` rồi `plsql-verify`; không chạy lại install/seed. Các lệnh sử dụng tài khoản quản trị PDB trong `.env`, cần quyền tạo procedure/trigger trong schema khác và cấp các quyền đối tượng trực tiếp.

`sql/install_plsql.sql` cấp quyền cần thiết, tạo 10 routine báo cáo và tạo hai trigger nghiệp vụ ở trạng thái DISABLED. Script kiểm tra đủ 12 đối tượng VALID rồi mới ENABLE hai trigger. Nếu biên dịch lỗi, script dừng và hiển thị `DBA_ERRORS`. DDL tự commit: việc cài lại module không phải giao dịch có thể rollback toàn bộ, nên thực hiện khi tạm ngừng thao tác nghiệp vụ.

Cài module **sau seed** vì tồn kho và COD trong bộ dữ liệu mẫu đã được cung cấp sẵn. Script seed từ chối chạy khi một trong hai trigger nghiệp vụ đang ENABLED. Cài module không tính lại dữ liệu lịch sử; các trigger chỉ tác động tới DML mới sau đó.

## Danh sách đối tượng

Tất cả function/procedure dưới đây thuộc `USER_BANHANG`, dùng `AUTHID DEFINER`, chỉ đọc dữ liệu và không COMMIT. Các procedure in kết quả qua DBMS_OUTPUT; chúng chưa cung cấp API trả SYS_REFCURSOR.

| Đối tượng | Tham số | Nội dung |
| --- | --- | --- |
| [DOANHTHUNGAY](../sql/plsql/functions/doanhthungay.sql) | Chi nhánh, ngày | Doanh thu sau giảm giá dòng hàng, chiết khấu và giảm giá điểm tích lũy |
| [TONGCK](../sql/plsql/functions/tongck.sql) | Chi nhánh, ngày | Chiết khấu cấp hóa đơn, tính trên tiền hàng sau giảm giá từng dòng |
| [TIMKIEM](../sql/plsql/procedures/timkiem.sql) | Chi nhánh, trạng thái | Vận đơn có trạng thái tương ứng |
| [HANGCHAY](../sql/plsql/procedures/hangchay.sql) | Chi nhánh, ngày | Mặt hàng bán nhiều nhất; trả đủ các mặt hàng đồng hạng |
| [KIEMHANG](../sql/plsql/procedures/kiemhang.sql) | Chi nhánh, ngưỡng tồn | Hàng có tồn kho nhỏ hơn hoặc bằng ngưỡng |
| [SOHANG](../sql/plsql/procedures/sohang.sql) | Chi nhánh, ngày | Số lượng bán theo mặt hàng; danh mục chưa bán có số lượng 0 |
| [TTDH](../sql/plsql/procedures/ttdh.sql) | Số điện thoại | Thông tin vận chuyển theo khách hàng |
| [CUOINGAY](../sql/plsql/procedures/cuoingay.sql) | Chi nhánh | Tồn kho hiện tại; không phải ảnh chụp tồn kho lịch sử |
| [GIAO](../sql/plsql/procedures/giao.sql) | Chi nhánh | Đơn đang vận chuyển, có hạn giao trong 24 giờ tới |
| [GIAM](../sql/plsql/procedures/giam.sql) | Chi nhánh | Hàng có tỷ lệ giảm giá tại chi nhánh lớn hơn 0 |

Ngày nhập theo **DD-MM-YYYY**, kiểm tra định dạng bằng `FXDD-MM-YYYY`; các báo cáo ngày từ chối ngày tương lai. Bộ lọc dùng khoảng `[ngày, ngày + 1)` để tính cả giao dịch có giờ/phút. Chi nhánh và trạng thái được chuẩn hóa chữ hoa/thường; số điện thoại tra theo định dạng đang lưu.

## Hai trigger nghiệp vụ

### USER_BANHANG.CAPNHAT

[capnhat.sql](../sql/plsql/business_triggers/capnhat.sql) chạy sau INSERT/UPDATE/DELETE của `CHITIETHOADONBAN`:

- Thêm dòng bán hàng: trừ tồn kho.
- Đổi số lượng: điều chỉnh phần chênh lệch.
- Đổi mặt hàng hoặc hóa đơn sang chi nhánh khác: hoàn lại tồn kho cũ rồi trừ tồn kho mới.
- Xóa dòng: hoàn lại số lượng đã bán.
- Từ chối số lượng NULL/không dương, dòng tồn kho thiếu/NULL hoặc tồn kho không đủ.

UPDATE tồn kho có điều kiện và thực hiện trong cùng transaction với câu DML gốc; lỗi trigger làm câu DML thất bại. Trigger không COMMIT. Nhiều giao dịch cập nhật nhiều mặt hàng theo thứ tự ngược nhau vẫn có thể gặp deadlock; bên gọi phải xử lý lỗi giao dịch phù hợp.

Chi nhánh được suy ra từ **nhân viên hiện tại trên hóa đơn**, theo mô hình gốc. Không đổi chi nhánh nhân viên hoặc nhân viên của hóa đơn có giao dịch tồn kho mà chưa đối soát; mô hình chưa lưu chi nhánh bán cố định trên hóa đơn. Trigger cũng chưa xử lý nhập kho, hủy nghiệp vụ ở cấp hóa đơn hoặc sổ lịch sử tồn kho.

### USER_GIAOHANG.UPCOD

[upcod.sql](../sql/plsql/business_triggers/upcod.sql) chạy trước INSERT phiếu vận đơn có liên kết hóa đơn:

```text
Tiền hàng = SUM(đơn giá × số lượng × (1 − giảm giá dòng / 100))
Tiền sau giảm = Tiền hàng × (1 − chiết khấu / 100 − giảm giá điểm / 100)
COD = ROUND(MAX(0, Tiền sau giảm + phí thu hộ + phí vận chuyển − đã thanh toán), 2)
```

Các khoản NULL được coi là 0. Hóa đơn chưa có chi tiết bị từ chối; phiếu không liên kết hóa đơn giữ COD được cung cấp. COD là giá trị tại lúc INSERT: thay đổi thanh toán, chi tiết hóa đơn hoặc sửa phiếu sau đó chưa tự tính lại. Mô hình chưa phân bổ COD cho nhiều phiếu cùng một hóa đơn; cần thống nhất quy tắc nghiệp vụ trước khi sử dụng trường hợp này.

## Ví dụ với cấu hình tập trung

Điền các biến sau trong `.env`; chỉ cần chúng khi chạy `plsql-demo`:

| Biến | Ý nghĩa |
| --- | --- |
| `PLSQL_BRANCH_ID` | Mã chi nhánh cần xem |
| `PLSQL_REPORT_DATE` | Ngày DD-MM-YYYY |
| `PLSQL_STOCK_THRESHOLD` | Ngưỡng tồn kho 0–9999 |
| `PLSQL_SHIPPING_STATUS` | Trạng thái như `Chờ Lấy Hàng` |
| `PLSQL_CUSTOMER_PHONE` | Số điện thoại dạng `0000-000-000` cần tra cứu |

```powershell
python scripts/run_database.py plsql-demo --check-config
python scripts/run_database.py plsql-demo
```

Có thể gọi trực tiếp trong SQL Developer bằng tài khoản sở hữu routine hoặc tài khoản đã được cấp EXECUTE:

```sql
SET SERVEROUTPUT ON
SELECT USER_BANHANG.DOANHTHUNGAY('CNSG01', '10-03-2024') FROM DUAL;
EXEC USER_BANHANG.KIEMHANG('CNSG01', 20);
```

Không cấp EXECUTE cho PUBLIC. Quyền đọc/ghi liên schema phục vụ compilation được liệt kê tại [01_grants.sql](../sql/plsql/01_grants.sql); chạy bằng role CONNECT/RESOURCE đơn thuần không thay thế các quyền trực tiếp này.

## Kiểm thử

```powershell
python scripts/format_sql.py --check
python scripts/check_sql.py
python scripts/test_config.py

# Trên PDB thử nghiệm đã cài module:
python scripts/run_database.py plsql-test
```

[smoke_test.sql](../sql/plsql/smoke_test.sql) tạo dữ liệu có mã `TEST*`, gọi đủ 10 routine và kiểm tra doanh thu, chiết khấu, COD, giá trị NULL, chuyển tồn kho và lỗi thiếu hàng. Script rollback dữ liệu thử khi thành công hoặc khi lỗi, không có DDL/COMMIT. Nếu mã TEST* đã tồn tại, INSERT thất bại và script rollback phần việc của nó. Chỉ chạy trên môi trường thử nghiệm; bộ test này không phải kiểm thử nhiều session đồng thời.

**Trạng thái:** đã kiểm tra tĩnh cấu trúc và định dạng, tham chiếu `%TYPE`, đường dẫn include và kiểm thử Python cho đầu vào. Chưa biên dịch hoặc chạy smoke test trên Oracle trong phiên bổ sung module. `plsql-verify` là bước xác minh runtime, không dựa vào việc CREATE chỉ in thông báo thành công.

## Các điều chỉnh so với báo cáo

- Đổi `HangChinhanh` thành `HANG_CHINHANH`, `MaPVD` thành `MAVANDON` và `%TYPE` của `GIAM` sang cột `MACHINHANH` có thật.
- Gắn schema cho routine/trigger; bổ sung grants trực tiếp và dấu `/` sau mỗi khối.
- Bổ sung bộ lọc ngày bị thiếu trong SOHANG; xử lý phần giờ và NULL trong phép tính.
- GIAO được định nghĩa rõ là **24 giờ tới**, không dùng phép so sánh DATE bằng đúng CURRENT_DATE và không bao gồm đơn đã quá hạn.
- Sửa tỷ lệ phần trăm COD, làm tròn tiền và chặn COD âm.
- Mở rộng CAPNHAT cho thay đổi mã hàng/mã hóa đơn và kiểm tra tồn kho; không tự sửa dữ liệu lịch sử.

Tham khảo kỹ thuật: [Oracle 19c CREATE TRIGGER](https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/CREATE-TRIGGER-statement.html) và [AUTHID / quyền của routine](https://docs.oracle.com/en/database/oracle/oracle-database/19/lnpls/invokers-rights-and-definers-rights-authid-property.html).
