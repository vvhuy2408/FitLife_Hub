# Task 5 — Nạp dữ liệu nhỏ của nhóm

Từ thư mục gốc repo, chạy trên SQL Server thử bằng tài khoản Windows có quyền tạo CSDL. Script yêu cầu một tên CSDL mới và dừng nếu tên đó đã tồn tại.

```powershell
.\scripts\nap-task5-chung.ps1 -ServerInstance localhost -TenCsdl FitLife_Task5_Chung
```

Nếu dùng SQL Server Express, truyền `-ServerInstance '.\SQLEXPRESS'`. Ngày của lịch PT mẫu là 12/11/2026. Có thể đổi qua `-NgayTap 2026-11-13` nếu ngày mới vẫn khớp lịch công tác và hiệu lực đăng ký.

## Trình tự nạp

1. Tạo schema từ [Final.sql](../sql/01-schema/Final.sql) rồi nạp [danh mục Spa](danh-muc-dich-vu-spa.sql) và [dữ liệu nền của Mỹ](data-chi-nhanh.sql).
2. Nạp hội viên và danh mục gói của Huy, rồi nạp hội viên KB3 của Quyên.
3. Nạp hóa đơn, kho và Loyalty của Quyên. Dùng chi nhánh 1 và 2, lễ tân 49, nhân viên bán hàng 55 và 56 theo dữ liệu của Mỹ. Hóa đơn gói dùng mã hội viên và gói đã nạp ở bước trước.
4. Nạp đăng ký, thẻ và log của Huy. Lấy `MaHV` và `MaDK` của hai ca `PT_A`, `PT_B` từ kết quả.
5. Nạp danh mục và lịch của Vỹ với hai PT 18 và 36 tại Bến Nghé. Lấy mã ca từ bước danh mục rồi ghép với mã hội viên, đăng ký ở bước 4.

## Đối soát và bàn giao

- Giữ các bảng kết quả PowerShell làm bảng mã. KB1 có QR, cổng, mốc UTC và quyền vào dự kiến. KB2 có mã PT, hội viên, đăng ký, ngày và ca. KB3 có mã hội viên, tài khoản Loyalty, sản phẩm và voucher.
- Ca KB1 AUTH dùng mốc 10:00 giờ Việt Nam ngày 01/11/2026. Các ca thanh toán và xét hạng có mốc riêng trong [hướng dẫn của Quyên](task5-hoa-don.md).
- Kết quả lần nạp kiểm tra có 12 chi nhánh, 60 nhân sự, 14 hội viên, 46 hóa đơn, 7 đăng ký, 7 thẻ, 8 check-in và 1 lịch PT. Chi nhánh 1 có 44 hóa đơn, thực thu 30.850.000 đồng. Chi nhánh 2 có 2 hóa đơn, thực thu 1.030.000 đồng.
- `PT_HET_BUOI` chờ đủ 12 buổi hoàn thành và hoa hồng. Khi đã nạp đủ dữ liệu đó, chạy [task5-pt-het-buoi.sql](task5-pt-het-buoi.sql) để kiểm tra và chốt đăng ký còn 0 buổi.
