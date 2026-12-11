const labels = {
  GiamDoc: 'Giám đốc', QuanLy: 'Quản lý chi nhánh', LeTan: 'Lễ tân',
  PT: 'Huấn luyện viên PT', HLV: 'Huấn luyện viên', KTV: 'Kỹ thuật viên Spa',
  KTV_Spa: 'Kỹ thuật viên Spa', KyThuatVien: 'Kỹ thuật viên Spa', NhanVienBanHang: 'Nhân viên bán hàng',
  BanHang: 'Nhân viên bán hàng', HoiVien: 'Hội viên',
  DangLamViec: 'Đang làm việc', DaNghiViec: 'Đã nghỉ việc',
  DangHoatDong: 'Đang hoạt động', DaKhoa: 'Đã khóa', BaoTri: 'Đang bảo trì', Hong: 'Bị hỏng',
  DaDat: 'Đã đặt', HoanThanh: 'Hoàn thành', DaHoanThanh: 'Hoàn thành', DaHuy: 'Đã hủy',
  HieuLuc: 'Có hiệu lực', ChoDuyet: 'Chờ duyệt', HetHan: 'Hết hạn', HetHieuLuc: 'Hết hiệu lực',
  TuChoi: 'Từ chối', DaThuHoi: 'Đã thu hồi', ThuHoi: 'Thu hồi',
  MayTap: 'Máy tập', ThietBiCong: 'Cổng check-in', Khac: 'Khác',
  TronGoi: 'Trọn gói', GoiPT: 'Huấn luyện cá nhân', GoiPT_VIP: 'Huấn luyện cá nhân VIP', VeSpaLe: 'Vé Spa lẻ',
  TaiQuay: 'Tại quầy', Online: 'Trực tuyến', TienMat: 'Tiền mặt', The: 'Thẻ / ATM',
  HienTai: 'Hiện tại', ChiNhanhKhac: 'Chi nhánh khác',
}

export const displayLabel = value => labels[value] ?? value ?? '—'
