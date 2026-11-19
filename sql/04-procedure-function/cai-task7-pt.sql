-- Task 7 — Vỹ. SQLCMD mode; chạy từ gốc FitLife_Hub.
-- Chọn CSDL đích bằng sqlcmd -d hoặc kết nối SSMS trước khi chạy.
-- CSDL phải có schema/FK Final.sql. Không tạo, đổi hoặc xóa CSDL ở file này.
-- Không tự áp dụng index B; index B chỉ dùng cho phép đo riêng.
:ON ERROR EXIT
:r sql/04-procedure-function/sp-dat-lich-hen-pt.sql
:r sql/04-procedure-function/sp-huy-lich-hen-pt.sql
:r sql/04-procedure-function/sp-hoan-thanh-buoi-pt.sql
:r sql/04-procedure-function/sp-luu-inbody.sql
:r sql/04-procedure-function/sp-gui-danh-gia-pt.sql
:r sql/04-procedure-function/task7-truy-van-pt.sql
:r sql/04-procedure-function/task7-muc-tieu-pt.sql
:r sql/05-trigger/task7-bao-ve-pt.sql
:r sql/04-procedure-function/task7-quyen-pt.sql
