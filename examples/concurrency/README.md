# Mô phỏng cập nhật tồn kho

`session2.sql` giữ phần Câu 9 của file gốc, gồm reset tồn kho, mô phỏng lost update và giải pháp `SELECT ... FOR UPDATE`. File này không được gọi từ `install.sql` hoặc `seed.sql`.

Chỉ thực hành trên database thử nghiệm. Chạy từng câu lệnh theo mốc T0–T7 trong hai cửa sổ kết nối cùng database; không chạy toàn bộ file liên tục. Các lệnh UPDATE/COMMIT sẽ thay đổi tồn kho của `HH0001` tại `CNSG01`.

File nguồn chỉ cung cấp **session 2**, chưa có kịch bản session 1. Các kết quả 25 và 20 trong comment giả định session 1 cũng trừ 5 sản phẩm theo đúng thứ tự phối hợp. Chạy session 2 riêng không chứng minh được lost update và không cho kết quả 20 ở phần khóa dòng.

Khi chuẩn bị session 1, hai giao dịch phải cùng đọc tồn kho ban đầu để minh họa lost update; với giải pháp khóa dòng, session 2 chờ session 1 COMMIT trước khi đọc và cập nhật. Reset tồn kho về 30 chỉ thực hiện trước khi bắt đầu mỗi mô phỏng, khi không có giao dịch giữ khóa.
