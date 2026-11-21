// ================================================================
// FILE: src/features/bao-cao/api.js
// Phụ trách: Mỹ (KB4, KB5, KB8 — Báo cáo & Phân tích)
// ================================================================
export const USE_MOCK = true
export const BASE_URL = '/api'

import { MOCK_12_CHI_NHANH, MOCK_TOP_GOI, MOCK_CHECKIN_KHUNG_GIO, MOCK_HOA_HONG, MOCK_NHAN_SU } from '../../mock'

const delay = (ms = 400) => new Promise(r => setTimeout(r, ms))

/** KB5 — sp_BaoCaoLapDayVaDoanhThuChiNhanh */
export async function baoCaoLapDayDoanhThu({ MaCN, TuNgay, DenNgay, LoaiKy, MocThoiGian }) {
  await delay()
  if (USE_MOCK) {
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
  const params = new URLSearchParams({ MaCN, TuNgay, DenNgay, LoaiKy, ...(MocThoiGian ? { MocThoiGian } : {}) })
  const res = await fetch(`${BASE_URL}/bao-cao/lap-day-doanh-thu?${params}`)
  return res.json()
}

/** KB8 — sp_BaoCaoDoanhThu12ChiNhanh6Thang */
export async function baoCao12ChiNhanh6Thang({ NgayChot }) {
  await delay()
  if (USE_MOCK) return {
    success: true,
    chiNhanh: MOCK_12_CHI_NHANH,
    topGoi: MOCK_TOP_GOI,
    tuNgay: '2026-05-21',
    denNgay: NgayChot || '2026-11-21',
  }
  const res = await fetch(`${BASE_URL}/bao-cao/12-chi-nhanh-6-thang?NgayChot=${NgayChot || ''}`)
  return res.json()
}

/** KB4 — sp_DieuChuyenNhanSu */
export async function dieuChuyenNhanSu(payload) {
  await delay(600)
  if (USE_MOCK) {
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
  const res = await fetch(`${BASE_URL}/nhan-su/dieu-chuyen`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  })
  return res.json()
}

/** KB4 — sp_BaoCaoHoaHongThang */
export async function baoCaoHoaHongThang({ Thang, Nam, MaCN }) {
  await delay()
  if (USE_MOCK) return {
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
  const res = await fetch(`${BASE_URL}/bao-cao/hoa-hong-thang?Thang=${Thang}&Nam=${Nam}&MaCN=${MaCN || ''}`)
  return res.json()
}

/** Danh sách nhân sự */
export async function getDanhSachNhanSu() {
  await delay(200)
  if (USE_MOCK) return { success: true, data: MOCK_NHAN_SU }
  const res = await fetch(`${BASE_URL}/nhan-su`)
  return res.json()
}
