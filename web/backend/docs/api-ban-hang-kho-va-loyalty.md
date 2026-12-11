# API bán hàng, kho và Loyalty

Cài CSDL và tài khoản theo [hướng dẫn đăng nhập](dang-nhap-demo.md). Bộ SQL gộp đã có thủ tục và quyền backend; không cần lặp lại các lệnh nạp seed cũ trong từng tài liệu thành viên.

## Hợp đồng API

Thành công `{ "data": ... }`; lỗi `{ "error": { "code", "message" } }`. Tên cột giữ theo SQL. Các route dùng phiên đăng nhập chung hoặc token tương thích của lễ tân (bán tại quầy) hoặc hội viên (tự gia hạn Online). Vai trò khác nhận 403.

| Method và đường dẫn | Vai trò | Thủ tục |
| --- | --- | --- |
| `GET /api/ban-goi/hoi-vien?tuKhoa=` | Lễ tân | `sp_TimHoiVienBanGoi` (2–100 ký tự) |
| `GET /api/ban-goi/goi?loaiGoi=` | Lễ tân, hội viên | `sp_DanhSachGoiBan`; `loaiGoi` là `TronGoi`/`GoiPT`/`VeSpaLe` hoặc bỏ trống |
| `GET /api/ban-goi/hoi-vien/:maHV/voucher` | Lễ tân; hội viên chỉ mã của mình | `sp_VoucherDungDuoc` |
| `GET /api/ban-goi/hoi-vien/:maHV/gia-han` | Lễ tân; hội viên chỉ mã của mình | `sp_DangKyCoTheGiaHan` |
| `POST /api/ban-goi/hoa-don` | Lễ tân, hội viên | `sp_LapHoaDonGoi` rồi `sp_XemHoaDon`; trả 201 |
| `GET /api/ban-goi/hoa-don/:maHD` | Lễ tân (chi nhánh mình), hội viên (hóa đơn của mình) | `sp_XemHoaDon` |
| `GET /api/ban-goi/hoi-vien/:maHV/hoa-don?soDong=` | Lễ tân (chi nhánh mình); hội viên chỉ mã của mình | `sp_HoaDonCuaHoiVien`; `soDong` 1–50, mặc định 10 |

Body lập hóa đơn của lễ tân:

```json
{ "maHV": 8, "phuongThucTT": "The", "danhSachGoi": [{ "maGoi": 4, "soLuong": 1 }], "maDoi": null, "maDKGiaHan": null }
```

- Lễ tân: API tự gán `KenhBan='TaiQuay'`, `MaCN`/`MaNV` lấy từ phiên đã xác thực. Gửi thêm `maCN`, `maNV`, `kenhBan`, giá hoặc trường lạ đều bị 400.
- Hội viên: không gửi `maHV`; API gán `KenhBan='Online'`, bắt buộc `maDKGiaHan` và chỉ `The`/`VNPay`.
- Kết quả gồm đầu hóa đơn (`MaHD`, `TongTien`, `GiamGia`, `ThanhTien`, `DiemCong`…), `ChiTiet`, `DangKyMoi` (có `MaDK` dùng cho check-in) và `SoDangKyTao`.
- Nếu hóa đơn đã ghi nhưng đọc lại lỗi, API vẫn trả 201 với `MaHD` và `CanhBao` để lễ tân không thanh toán lần hai.
- Lỗi thường gặp: 409 `59013–59016` voucher sai chủ/hết hạn/đã dùng, 409 `2601` hai yêu cầu dùng cùng voucher, 409 `52610` gia hạn một Trọn gói đã hết hạn trong khi hội viên còn Trọn gói khác hiệu lực, 403 `59003/59004` không phải lễ tân hoặc không công tác ở chi nhánh, 400 `59214/59215` vé Spa sai cách bán. Lỗi SQL lạ trả 500 chung, không lộ câu SQL.


## Bán lẻ sản phẩm CN11 trên web

Màn bán lẻ phục vụ nhân viên bán hàng đang công tác tại chi nhánh.

| Phần | Nội dung |
| --- | --- |
| Đăng nhập demo | Vai trò `NhanVienBanHang` (cần `maNV`, `maCN`) được hỗ trợ trong `auth.mjs`, `create-demo-account.mjs`, `identity-session.mjs`. Phiên kiểm tra `CHUC_VU.TenCV = 'NhanVienBanHang'` và đang công tác tại chi nhánh như các vai trò khác |
| API `/api/ban-le` | `GET /san-pham?tuKhoa=&maDM=` → `sp_TraCuuTonKho`; `GET /hoi-vien?tuKhoa=`, `GET /hoi-vien/:maHV/voucher`; `POST /hoa-don` → `sp_LapHoaDonBanLe` (TVP `dbo.DS_SAN_PHAM_BAN`) rồi `sp_XemHoaDon`; `GET /hoa-don/:maHD` (chỉ chi nhánh của nhân viên). Chỉ vai trò `NhanVienBanHang`; `MaNV`/`MaCN` lấy từ phiên đã xác thực |
| Màn hình | Lưới sản phẩm có tồn (Còn / Sắp hết ≤ 5 / Hết hàng), lọc danh mục, tìm không dấu; giỏ hàng có cảnh báo vượt tồn; khách vãng lai hoặc hội viên; voucher chỉ cho hội viên; thẻ hóa đơn và tồn trước/sau đọc lại từ SQL |
| Lỗi | `59107` thiếu tồn: giữ chi tiết từ SQL, màn đổi `MaSP` sang tên và giữ giỏ hàng. `59602`/`59003`/`59004` sai chức vụ hoặc chi nhánh → 403. Voucher dùng chung mã 590xx với bán gói |
| Body `POST /hoa-don` | `{ "maHV": 8 \| null, "phuongThucTT": "TienMat", "danhSachSP": [{ "maSP": 5, "soLuong": 2 }], "maDoi": 6 \| null }`; mỗi `maSP` một dòng, số lượng 1–1000; khách vãng lai gửi `maDoi` bị 400 |

Bước xác nhận thu tiền: bấm *Thanh toán* chỉ mở cửa sổ xác nhận; tiền mặt phải nhập tiền khách đưa đủ (hiện tiền thối), thẻ phải tick "Máy POS đã báo giao dịch thành công", VNPay hiện QR minh họa và phải tick đã nhận thông báo. Chỉ khi bấm *Xác nhận đã thu tiền* web mới gọi API. Khớp mô hình CSDL hiện có (hóa đơn chỉ ghi khi thanh toán thành công), không đổi schema hay dữ liệu; tiền khách đưa và xác nhận POS/VNPay chỉ hiển thị, không lưu.

Giao diện theo hướng quầy bán thật: không hiện mã kỹ thuật (MaSP, MaHV, MaNV, MaDoi) và không ghi chú kỹ thuật; lọc sản phẩm theo từng chữ (không dấu); nút **+** khóa khi số lượng trong giỏ bằng tồn của chi nhánh (vẫn giữ lỗi 59107 cho trường hợp quầy khác vừa bán trước).


## Chặn mua mới Trọn gói khi còn hạn

`sp_TaoDangKyGoi` cho Trọn gói mua mới bắt đầu ngay hôm nay, nên hội viên còn gói vẫn mua thêm được một gói chồng thời gian. Phần Quyên chặn ở hai lớp, không sửa thủ tục của Huy:

- Màn bán gói: tab **Mua mới** khóa thẻ Trọn gói khi hội viên còn Trọn gói hiệu lực và nhắc chuyển sang **Gia hạn**; mỗi đơn mua mới tối đa một Trọn gói, số lượng 1.
- API: trước `sp_LapHoaDonGoi`, repository gọi `dbo.sp_KiemTraMuaMoiTronGoi` (`task7-tra-cuu-ban-goi.sql`, quyền `flh_api` trong `task7-quyen-hoa-don.sql`). Lỗi `59412` (409, câu báo có ngày hết hạn) và `59413` (400, quá một Trọn gói).

Kiểm tra là bước đọc riêng trước giao dịch lập hóa đơn, nên hai quầy cùng bán cho một hội viên trong cùng tích tắc vẫn có thể lọt; muốn chặn tuyệt đối cần đưa điều kiện vào `sp_TaoDangKyGoi` (thủ tục của Huy).


## Loyalty và hóa đơn trên màn hội viên CN12–CN13

Các tab Loyalty, voucher và hóa đơn đọc dữ liệu của hội viên đã đăng nhập.

| Phần | Nội dung |
| --- | --- |
| API `/api/loyalty` (`src/modules/loyalty/`) | Chỉ vai trò `HoiVien`; `MaHV` lấy từ phiên, không nhận từ URL/body (BR-REV01). `GET /cua-toi?soDong=` → `sp_TraCuuLoyaltyHoiVien` (5 bảng: `TongQuan`, `ChiTieuThang`, `LichSuDiem`, `HoaDon`, `LichSuHang`; `soDong` 1–500, mặc định 50); `GET /uu-dai` → `sp_DanhSachUuDaiDoiDuoc`; `GET /voucher` → `sp_VoucherDungDuoc`; `POST /doi-voucher` `{ "maUuDai": 1 }` → `sp_DoiDiemLayVoucher`, trả 201 |
| Lỗi | 59501–59506, 59701–59703 đổi sang HTTP; 59505 (không đủ điểm) giữ câu SQL có số điểm |
| Đầu trang hội viên | Thẻ tóm tắt hạng, điểm, chi tiêu 12 tháng; bấm để mở tab điểm |
| Tab *Điểm Loyalty (CN12)* | Hạng, điểm, chi tiêu 12 tháng, tiến độ lên hạng; lịch sử điểm (hiện 8 dòng, nút *Xem thêm*), chi tiêu tháng, lịch sử hạng |
| Tab *Voucher (CN13)* | Voucher chưa dùng gộp theo tên và mệnh giá thành một thẻ có nhãn ×N, hiện hạn gần nhất và các mốc hạn khi mở; danh sách ưu đãi đổi điểm dạng bảng gọn. Đổi điểm có hộp xác nhận, chặn bấm hai lần, mất phản hồi thì nhắc tải lại trước khi đổi lần nữa |
| Tab *Hóa đơn của tôi* | `GET /api/loyalty/hoa-don?trang=&soDong=&kenhBan=&tuNgay=&denNgay=&tuKhoa=` → thủ tục mới `sp_TraCuuHoaDonCuaToi` (`task7-tra-cuu-ban-goi.sql`, lỗi 59414–59417, quyền `flh_api` trong `task7-quyen-hoa-don.sql`). 10 hóa đơn mỗi trang, lọc và đếm trong SQL nên số trang, tổng tiền đúng theo bộ lọc; tìm theo số hóa đơn, tên chi nhánh hoặc voucher. Xem chi tiết qua `GET /api/ban-goi/hoa-don/:maHD` (hội viên chỉ xem hóa đơn của mình). `sp_HoaDonCuaHoiVien` của màn lễ tân giữ nguyên |



## Kiểm thử

Tại backend chạy `npm run test:sales-services`; tại frontend chạy `npm run test:sales-services`. Các kiểm thử tích hợp SQL cần môi trường riêng và repo đầy đủ. Mã kiểm thử vẫn được giữ; ảnh, nhật ký làm việc và kết quả chạy cũ không thuộc bộ source bàn giao.
