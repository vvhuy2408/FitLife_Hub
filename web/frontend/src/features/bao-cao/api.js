// ================================================================
// FILE: src/features/bao-cao/api.js
// Phụ trách: Mỹ (KB4, KB5, KB8, CN14, CN16, CN18, CN19 & Chính sách hoa hồng)
// ================================================================
export const USE_MOCK = false
import { huyRequest } from '../huy-session'
import {
  MOCK_12_CHI_NHANH, MOCK_TOP_GOI, MOCK_CHECKIN_KHUNG_GIO, MOCK_HOA_HONG, MOCK_NHAN_SU,
  MOCK_BAN_CHAY_CN14, MOCK_PHAN_BO_HANG_CN16, MOCK_NHAN_SU_LICH_SU_CN18,
  MOCK_KTV_CHUYEN_MON_SPA, MOCK_THIET_BI_CN19, MOCK_CHINH_SACH_HOA_HONG
} from '../../mock'

const delay = (ms = 300) => new Promise(r => setTimeout(r, ms))

async function reportRequest(path, options) {
  try {
    return await huyRequest(path, { ...options, raw: true })
  } catch (error) {
    return { success: false, code: error.code, message: error.message, uncertain: error.uncertain || (options?.method && options.method !== 'GET' && (!error.status || error.status >= 500)) }
  }
}

export async function getChiNhanhBaoCao() {
  if (USE_MOCK) return { success: true, data: MOCK_12_CHI_NHANH }
  return reportRequest('/bao-cao/chi-nhanh')
}

/** KB5 — sp_BaoCaoLapDayVaDoanhThuChiNhanh */
export async function baoCaoLapDayDoanhThu({ MaCN, TuNgay, DenNgay, LoaiKy, MocThoiGian }) {
  if (USE_MOCK) {
    await delay()
    const mocT = MocThoiGian ? new Date(MocThoiGian) : new Date()
    const h = mocT.getHours()
    const start = Math.max(0, h - 1)
    const inWindow = MOCK_CHECKIN_KHUNG_GIO.slice(start, h + 1).reduce((s, r) => s + r.TrungBinhLuotMoiNgay, 0)
    return {
      success: true,
      kpiLapDay: {
        SoKhachDangTapUocTinh: inWindow,
        SucChuaToiDa: 600,
        TyLeLapDayUocTinhPhanTram: parseFloat((inWindow / 600 * 100).toFixed(2)),
        TrangThaiCongSuat: inWindow < 100 ? 'Thấp' : inWindow < 300 ? 'Bình thường' : inWindow < 480 ? 'Đông đúc' : 'Quá tải',
      },
      khungGio: MOCK_CHECKIN_KHUNG_GIO,
      doanhThu: [
        { KyBaoCao: TuNgay + ' → ' + DenNgay, TongSoHoaDon: 47, TongDoanhThu: 285000000, DoanhThuTrungBinhMoiHoaDon: 6063829 }
      ],
      kpiDoanhThu: { TongSoHoaDon: 47, TongDoanhThu: 285000000 },
    }
  }
  const params = new URLSearchParams({ ...(MaCN ? { MaCN } : {}), ...(TuNgay ? { TuNgay } : {}), ...(DenNgay ? { DenNgay } : {}), ...(LoaiKy ? { LoaiKy } : {}), ...(MocThoiGian ? { MocThoiGian } : {}) })
  return reportRequest(`/bao-cao/lap-day-doanh-thu?${params}`)
}

/** KB8 — sp_BaoCaoDoanhThu12ChiNhanh6Thang */
export async function baoCao12ChiNhanh6Thang({ NgayChot }) {
  if (USE_MOCK) {
    await delay()
    return {
      success: true,
      chiNhanh: MOCK_12_CHI_NHANH,
      topGoi: MOCK_TOP_GOI,
      tuNgay: '2026-05-21',
      denNgay: NgayChot || '2026-11-21',
    }
  }
  return reportRequest(`/bao-cao/12-chi-nhanh-6-thang?NgayChot=${NgayChot || ''}`)
}

/** KB4 — sp_DieuChuyenNhanSu */
export async function dieuChuyenNhanSu(payload) {
  if (USE_MOCK) {
    await delay(500)
    if (payload.MaNV === payload.MaNV_Duyet) {
      return { success: false, code: '54008', message: 'Người duyệt không được trùng với nhân sự cần điều chuyển.' }
    }
    return {
      success: true,
      data: {
        MaDieuChuyenMoi: Date.now(),
        HoTenNhanVien: 'Võ Văn Thắng',
        TenCN_Cu: 'FitLife Quận 1',
        TenCN_Moi: `Chi nhánh ${payload.MaCN_Moi}`,
        NgayKetThuc_Cu: payload.NgayBatDau_Moi,
        NgayBatDau_Moi: payload.NgayBatDau_Moi,
        ThongBao: 'Điều chuyển nhân sự thành công.',
      }
    }
  }
  const { MaNV, MaCN_Moi, NgayBatDau_Moi } = payload
  return reportRequest('/nhan-su/dieu-chuyen', { method: 'POST', body: { MaNV, MaCN_Moi, NgayBatDau_Moi } })
}

/** KB4 — sp_BaoCaoHoaHongThang */
export async function baoCaoHoaHongThang({ Thang, Nam, MaCN }) {
  if (USE_MOCK) {
    await delay()
    return {
      success: true,
      kpi: { TongBuoiTapToanHeThong: 462, TongHoaHongChiTra: 46200000, SoHLVDuocChiTra: 38 },
      tongHop: MOCK_HOA_HONG,
      chiTietDieuChuyen: MOCK_HOA_HONG.map((h, i) => ({
        MaBuoiTap: 100 + i, NgayTap: `2026-${String(Thang).padStart(2,'0')}-${10 + i * 5}`,
        TenGoi: 'Gói PT 10 Buổi', MaCN: h.MaCN, TenChiNhanh: h.TenChiNhanh,
        SoTienHoaHong: h.TongHoaHong / h.SoBuoiHoanThanh,
        ThoiGianGhiNhan: new Date().toISOString(),
      })),
    }
  }
  return reportRequest(`/bao-cao/hoa-hong-thang?Thang=${Thang}&Nam=${Nam}&MaCN=${MaCN || ''}`)
}

/** Danh sách nhân sự */
export async function getDanhSachNhanSu() {
  if (USE_MOCK) {
    await delay(150)
    return { success: true, data: MOCK_NHAN_SU }
  }
  return reportRequest('/nhan-su')
}

/** CN14 — sp_ThongKeGoiVaSanPhamBanChay */
export async function thongKeBanChayCN14({ MaCN, TuNgay, DenNgay, TopGoi = 5, TopSanPham = 10 }) {
  if (USE_MOCK) {
    await delay()
    return { success: true, ...MOCK_BAN_CHAY_CN14 }
  }
  const params = new URLSearchParams({
    ...(MaCN ? { MaCN } : {}),
    ...(TuNgay ? { TuNgay } : {}), ...(DenNgay ? { DenNgay } : {}),
    TopGoi, TopSanPham
  })
  return reportRequest(`/bao-cao/ban-chay?${params}`)
}

/** CN16 — sp_ThongKePhanBoHangHoiVien */
export async function thongKePhanBoHangCN16({ MaCN }) {
  if (USE_MOCK) {
    await delay()
    return { success: true, ...MOCK_PHAN_BO_HANG_CN16 }
  }
  const params = new URLSearchParams({ ...(MaCN ? { MaCN } : {}) })
  return reportRequest(`/bao-cao/phan-bo-hang?${params}`)
}

/** CN18 — sp_DanhSachNhanSuVaLichSuDieuChuyen */
export async function danhSachNhanSuVaLichSuCN18({ MaCN, MaNV_CanXem, CheDoXem = 'TatCa' }) {
  if (USE_MOCK) {
    await delay()
    return { success: true, ...MOCK_NHAN_SU_LICH_SU_CN18 }
  }
  const params = new URLSearchParams({
    ...(MaCN ? { MaCN } : {}),
    ...(MaNV_CanXem ? { MaNV_CanXem } : {}), CheDoXem
  })
  return reportRequest(`/bao-cao/nhan-su-dieu-chuyen?${params}`)
}

/** CN18 (bổ sung) — sp_TraCuuChuyenMonKtvSpa */
export async function traCuuChuyenMonKtvSpa(maKTV) {
  if (USE_MOCK) {
    await delay()
    return { success: true, ...MOCK_KTV_CHUYEN_MON_SPA }
  }
  return reportRequest(`/bao-cao/nhan-su/${encodeURIComponent(maKTV)}/chuyen-mon-spa`)
}

/** CN18 (bổ sung) — sp_CapNhatChuyenMonKtvSpa */
export async function capNhatChuyenMonKtvSpa({ MaKTV, MaChuyenMon, HanhDong }) {
  if (USE_MOCK) {
    await delay()
    const target = MOCK_KTV_CHUYEN_MON_SPA.chuyenMon.find(item => item.MaChuyenMon === Number(MaChuyenMon))
    if (HanhDong === 'Go' && target && target.SoLichSapToi > 0) {
      return { success: false, code: '56213', message: 'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.' }
    }
    if (target) target.DaGanChoKTV = HanhDong === 'Them'
    return { success: true, data: { MaKTV, MaChuyenMon, HanhDong, ThongBao: HanhDong === 'Them' ? 'Đã gán chuyên môn Spa thành công.' : 'Đã gỡ chuyên môn Spa khỏi phân công.' } }
  }
  return reportRequest(`/bao-cao/nhan-su/${encodeURIComponent(MaKTV)}/chuyen-mon-spa`, {
    method: 'POST',
    body: { MaChuyenMon, HanhDong },
  })
}

/** CN19 — sp_DanhSachThietBiVaBaoTri */
export async function danhSachThietBiVaBaoTriCN19({ MaCN, Loai, TrangThai }) {
  if (USE_MOCK) {
    await delay()
    return { success: true, ...MOCK_THIET_BI_CN19 }
  }
  const params = new URLSearchParams({
    ...(MaCN ? { MaCN } : {}),
    ...(Loai ? { Loai } : {}), ...(TrangThai ? { TrangThai } : {})
  })
  return reportRequest(`/bao-cao/thiet-bi?${params}`)
}

/** CN19 — sp_CapNhatTrangThaiThietBi */
export async function capNhatTrangThaiThietBi(payload) {
  if (USE_MOCK) {
    await delay(300)
    return { success: true, data: { ...payload, ThongBao: 'Cập nhật tình trạng thiết bị thành công.' } }
  }
  return reportRequest('/bao-cao/thiet-bi/cap-nhat', { method: 'POST', body: payload })
}

/** Quản lý chính sách hoa hồng: Tra cứu */
export async function traCuuChinhSachHoaHong({ MaCN, LoaiGoi, NgayKhaoSat, TrangThai }) {
  if (USE_MOCK) {
    await delay()
    return { success: true, data: MOCK_CHINH_SACH_HOA_HONG }
  }
  const params = new URLSearchParams({
    ...(MaCN ? { MaCN } : {}),
    ...(LoaiGoi ? { LoaiGoi } : {}), ...(NgayKhaoSat ? { NgayKhaoSat } : {}),
    ...(TrangThai ? { TrangThai } : {})
  })
  return reportRequest(`/bao-cao/chinh-sach-hoa-hong?${params}`)
}

/** Quản lý chính sách hoa hồng: Lập / Đề xuất */
export async function lapChinhSachHoaHong(payload) {
  if (USE_MOCK) {
    await delay(400)
    return { success: true, data: [{ ...payload, MaChinhSach: Date.now(), TrangThai: payload.BanHanhNgay ? 'HieuLuc' : 'ChoDuyet' }] }
  }
  return reportRequest('/bao-cao/chinh-sach-hoa-hong/lap', { method: 'POST', body: payload })
}

/** Quản lý chính sách hoa hồng: Duyệt / Xử lý */
export async function pheDuyetChinhSachHoaHong(payload) {
  if (USE_MOCK) {
    await delay(400)
    return { success: true, data: { ...payload, ThongBao: 'Xử lý chính sách hoa hồng thành công.' } }
  }
  return reportRequest('/bao-cao/chinh-sach-hoa-hong/duyet', { method: 'POST', body: payload })
}

/** Job 01:00 — Kích hoạt tổng hợp KB5 */
export async function chayJobTongHopKB5(payload) {
  if (USE_MOCK) {
    await delay(600)
    return {
      success: true,
      data: {
        TuNgay: payload.TuNgay || '2026-10-14',
        DenNgay: payload.DenNgay || '2026-10-14',
        SoBanGhiDoanhThuDongBo: 12,
        SoBanGhiCheckInDongBo: 288,
        ThoiGianThucThiUTC: new Date().toISOString(),
        TrangThai: 'Đã cập nhật báo cáo thành công.',
      }
    }
  }
  return reportRequest('/bao-cao/tong-hop-kb5', { method: 'POST', body: payload })
}
