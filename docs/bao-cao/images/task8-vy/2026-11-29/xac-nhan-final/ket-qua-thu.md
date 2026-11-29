# Task 08 Vỹ — xác nhận seed chung và cookie ngày 29/11/2026

**Đạt 14/14 ca**, gồm luồng React → API Node.js chung → SQL Server 2022 thật. Lưu **31 truy vấn đối soát SQL, 5 ảnh**, log và manifest. Kết quả này bổ sung phần đăng nhập/seed chung còn thiếu ở lượt fixture cô lập ngày 24/11; không dùng thời gian chạy làm số đo Task 09.

## Nguồn và môi trường

- Engine SQL Server 2022 Express (64-bit) `16.0.1220.3`, compatibility 160; Windows Authentication qua ODBC Driver 17.
- CSDL lượt thử: `FitLife_Task8_PT_Chung_e8124c0d13cf498db3a408c1fa756f9a`, dựng bằng [seed Task 5 chung](../../../../../../scripts/nap-task5-chung.ps1), sau đó cài SP/trigger PT thật. Không sửa bộ đếm hay giá nguồn để tạo kết quả.
- Backend dùng `createApp` hiện hành, các repository dùng một pool SQL và `sessionRepository` xác minh danh tính từ seed. Bốn tài khoản thử chỉ giữ hash/mật khẩu trong bộ nhớ của lượt chạy; React dùng form đăng nhập và cookie `HttpOnly`, `SameSite=Strict`. Không dùng Bearer.
- Hội viên A: `MaHV=1`, `MaDK=5`; hội viên B: `MaHV=2`, `MaDK=6`; PT A/B: `18/36`; chi nhánh `1`; ca `1` (17–18 giờ). Ngày tập UI **02/12/2026**, ca đồng thời riêng **03/12/2026**.
- Thời điểm chạy: 22:49 ngày 29/11/2026 giờ Việt Nam. [JSON](doi-soat-sql.json) lưu dấu thời gian UTC, SQL/parameters/results, các ca kiểm tra, ảnh và SHA-256 mã nguồn.

## Kết quả chính

| Bước qua React/cookie | Lịch | Buổi còn | Chi tiết buổi | Dòng hoa hồng | Tiền hoa hồng | Lần đo | BMI |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| Đặt lần đầu (`MaLichHen=2`) | `DaDat` | 12 | 0 | 0 | — | 0 | — |
| Hủy đúng hạn (lịch 2) | `DaHuy` | 12 | 0 | 0 | — | 0 | — |
| Đặt lại và PT hoàn thành (`MaLichHen=3`, `MaBuoiTap=1`) | `HoanThanh` | 11 | 1 | 1 | 8.333đ | 0 | — |
| Thêm InBody (`MaInBody=1`) | `HoanThanh` | 11 | 1 | 1 | 8.333đ | 1 | 22,49 |
| Sửa cùng InBody | `HoanThanh` | 11 | 1 | 1 | 8.333đ | 1 | 23,53 |

Giá nguồn seed là 1.000.000đ/12 buổi, hoa hồng 10%; buổi đầu ghi `ROUND(100000/12)=8.333đ`. Sửa số đo từ 170 cm/65 kg sang 68 kg chỉ tính lại BMI, không tạo thêm lần đo hoặc hoa hồng.

Các ca lỗi/quyền được đối soát dữ liệu trước/sau: sai vai trò, tra đăng ký người khác, hủy sai chủ, PT hoàn thành buổi người khác, gọi hoàn thành lặp, InBody sai PT/học viên. Các lần từ chối không đổi lịch, đăng ký, buổi, InBody và hoa hồng. Ca hai cookie tranh cùng PT/ngày/ca trả **một 201, một 409/56011**, SQL có đúng một lịch và bộ đếm không đổi. Không ghi nhận lỗi JavaScript hoặc header Bearer ở các màn đã thử.

## Minh chứng

1. [Đặt lịch qua cookie](01-dat-lich-cookie.png).
2. [Hủy lịch qua cookie](02-huy-lich-cookie.png).
3. [PT hoàn thành qua cookie](03-hoan-thanh-cookie.png).
4. [Thêm InBody](04-inbody-cookie.png).
5. [Sửa cùng InBody](05-sua-inbody-cookie.png).

[Log runner](runner.log), [đối soát SQL và hash](doi-soat-sql.json), [manifest](manifest.json), [kết quả dọn](cleanup.json). Ảnh được chụp sau truy vấn SQL tương ứng; JSON ghi ID truy vấn và thời điểm từng ảnh. Đã kiểm tra năm hash ảnh khớp JSON; đã xem ảnh hoàn thành để kiểm tra nội dung hiển thị.

## Chạy lại và giới hạn

Từ gốc repo, cần SQL Server 2022, Node.js 22.12+, Microsoft Edge và dependencies đã cài bằng `npm ci` trong `web/backend` và `web/frontend`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test-task8-pt-seed-chung.ps1 -ServerInstance .\MSSQL2022 -EvidenceDirectory docs/bao-cao/images/task8-vy/chay-lai-seed-chung
```

[Runner PowerShell](../../../../../../scripts/test-task8-pt-seed-chung.ps1) tạo tên GUID mới và từ chối CSDL đã tồn tại; [runner trình duyệt](../../../../../../web/backend/test/pt-seed-chung-browser.mjs) dùng cookie thật và đối soát SQL. Có thể truyền `-NgayTap` để chọn ngày khác còn ở tương lai cho ca hủy đúng hạn. Dùng thư mục đầu ra mới để giữ nguyên lượt xác nhận này.

Đã đóng API/Vite/Edge/pool, xóa cache tạm và đúng CSDL GUID sở hữu; không sửa `.env`, tài khoản local hoặc CSDL có sẵn. Kết quả chỉ xác nhận phần Vỹ trên seed chung, chưa chứng minh toàn bộ năm vai trò hay HTTP qua SQL service login ít quyền thật. SQL hiện chưa quy định giờ sớm nhất hoàn thành; thao tác hoàn thành ngày tương lai ở đây dùng để kiểm tra giao dịch, không chứng minh quy tắc thời gian đó.
