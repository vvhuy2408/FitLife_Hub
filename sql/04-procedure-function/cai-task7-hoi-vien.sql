:ON ERROR EXIT
-- Chạy sqlcmd tại thư mục gốc repo, -d CSDL_Thu -I -b -f 65001.
-- Final.sql và dữ liệu nền phải được nạp trước. Không tạo CSDL/login/job.
:r sql/04-procedure-function/sp-tao-dang-ky-goi-hoi-vien.sql
:r sql/05-trigger/trg-giu-quyen-loi-goi-hoi-vien.sql
:r sql/04-procedure-function/sp-kiem-tra-check-in-hoi-vien.sql
:r sql/04-procedure-function/sp-thanh-toan-chung-hoa-don.sql
:r sql/04-procedure-function/sp-thanh-toan-goi-hoa-don.sql
:r sql/04-procedure-function/task7-tra-cuu-ban-goi.sql
:r sql/04-procedure-function/sp-dat-lich-hen-spa.sql
:r sql/04-procedure-function/sp-huy-lich-hen-spa.sql
:r sql/05-trigger/trg-giu-phan-cong-lich-spa.sql
:r sql/04-procedure-function/task7-hoi-vien-the.sql
:r sql/04-procedure-function/task7-tra-cuu-hoi-vien.sql
:r sql/04-procedure-function/task7-quyen-hoi-vien.sql
