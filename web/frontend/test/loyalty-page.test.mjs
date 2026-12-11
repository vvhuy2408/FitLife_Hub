// Kiểm thử màn Loyalty và Hóa đơn của hội viên (Quyên, CN12–CN13) với fetch giả.
import assert from 'node:assert/strict';
import { test, before, after } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

let vite, Parent, AppProvider, connectToken, disconnectToken;
const oldFetch = globalThis.fetch, oldDocument = globalThis.document, oldMode = process.env.VITE_AUTH_MODE;
const text = n => typeof n === 'string' ? n : n?.children?.map(text).join('') || '';
const cells = tree => tree.root.findAllByType('td').map(n => text(n)).join('|');
const button = (tree, label) => tree.root.findAllByType('button').find(n => n.props['aria-label'] === label || text(n).trim().startsWith(label));
before(async () => {
  process.env.VITE_AUTH_MODE = 'login'; globalThis.document = { body: { style: {} } };
  vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  ({ default: Parent } = await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx'));
  ({ AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx'));
  ({ connectToken, disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
});
after(async () => {
  disconnectToken(); globalThis.fetch = oldFetch; globalThis.document = oldDocument; await vite.close();
  if (oldMode === undefined) delete process.env.VITE_AUTH_MODE; else process.env.VITE_AUTH_MODE = oldMode;
});
function setup() {
  const s = { diem: 1500, voucher: [], doi: [], hoaDonDoc: [], hoaDonQuery: [], paths: [] };
  globalThis.fetch = async (url, options) => {
    const u = new URL(url, 'http://local'), path = u.pathname;
    s.paths.push(path);
    if (path.endsWith('/identity/session')) return Response.json({ data: { role: 'HoiVien', MaHV: 1, HoTen: 'Member' } });
    if (path === '/api/loyalty/cua-toi') return Response.json({ data: {
      TongQuan: { MaHV: 1, DiemHienTai: s.diem, TenHang: 'Silver', NguongHangHienTai: 0, ChiTieu12Thang: 1500000,
        TuThang: '2025-12-01', DenThang: '2026-11-01', HangKeTiep: 'Gold', NguongHangKeTiep: 5000000, ChiTieuConThieu: 3500000 },
      ChiTieuThang: [{ Nam: 2026, Thang: 11, TongChiTieu: 1500000 }],
      LichSuDiem: s.lichSu ?? [{ MaLSTD: 1, ThoiGianVN: '2026-11-20 10:00', LoaiBienDong: 'CongDiem', DiemBienDong: 1500, MaHD: 70 }],
      HoaDon: [], LichSuHang: [] } });
    if (path === '/api/loyalty/uu-dai') return Response.json({ data: [
      { MaUuDai: 1, TenUuDai: 'Giảm 100k thật', DiemCanDoi: 1000, GiaTriGiam: 100000, SoNgayHieuLuc: 30, DuDiem: s.diem >= 1000 ? 1 : 0 },
      { MaUuDai: 2, TenUuDai: 'Giảm 1 triệu', DiemCanDoi: 9000, GiaTriGiam: 1000000, SoNgayHieuLuc: 30, DuDiem: 0 }] });
    if (path === '/api/loyalty/voucher') return Response.json({ data: s.voucher });
    if (path === '/api/loyalty/doi-voucher') {
      s.doi.push(JSON.parse(options.body)); s.diem -= 1000
      s.voucher = [...s.voucher, { MaDoi: 9, TenUuDai: 'Giảm 100k thật', GiaTriGiam: 100000, HanSuDung: '2026-12-30' }]
      return Response.json({ data: { MaDoi: 9, TenUuDai: 'Giảm 100k thật', HanSuDung: '2026-12-30', DiemConLai: s.diem } }, { status: 201 });
    }
    if (path === '/api/loyalty/hoa-don') {
      s.hoaDonQuery.push(Object.fromEntries(u.searchParams))
      const tatCa = Array.from({ length: 23 }, (_, i) => ({ MaHD: 100 - i, NgayLapVN: '2026-11-20 10:00', TenCN: 'Bến Nghé',
        KenhBan: i % 2 ? 'Online' : 'TaiQuay', PhuongThucTT: 'The', TongTien: 100000, GiamGia: 0, ThanhTien: 100000 }))
        .filter(h => !u.searchParams.get('kenhBan') || h.KenhBan === u.searchParams.get('kenhBan'))
      const trang = Number(u.searchParams.get('trang')), soDong = Number(u.searchParams.get('soDong'))
      return Response.json({ data: { TongSo: tatCa.length, TongThanhTien: tatCa.length * 100000, SoTrang: Math.max(1, Math.ceil(tatCa.length / soDong)),
        Trang: trang, SoDong: soDong, HoaDon: tatCa.slice((trang - 1) * soDong, trang * soDong) } })
    }
    if (path.match(/\/ban-goi\/hoa-don\/\d+$/)) { s.hoaDonDoc.push(path); return Response.json({ data: { MaHD: 70, NgayLapVN: '2026-11-20 10:00', TenCN: 'Bến Nghé',
      KenhBan: 'TaiQuay', PhuongThucTT: 'The', TongTien: 1500000, GiamGia: 0, ThanhTien: 1500000, DiemCong: 1500,
      ChiTiet: [{ MaCTHD: 1, TenHang: 'Whey Protein thật', SoLuong: 2, DonGia: 750000, ThanhTienDong: 1500000 }], DangKyMoi: [] } }); }
    return Response.json({ data: [] }); // Các tab khác của trang hội viên.
  };
  return s;
}
async function mount(options) {
  await connectToken('member-token'); let tree;
  await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Parent)), options); });
  return tree;
}

test('Tab Điểm Loyalty hiện hạng, điểm, lịch sử và thu gọn lịch sử dài', async () => {
  const s = setup(); s.lichSu = Array.from({ length: 12 }, (_, i) => ({ MaLSTD: 100 + i, ThoiGianVN: '2026-11-20 10:00',
    LoaiBienDong: 'TruDiem', DiemBienDong: -200, TenUuDai: `Voucher dòng ${i}` }));
  const scrolls = [];
  const tree = await mount({ createNodeMock: element => element.props.className === 'space-y-6 scroll-mt-4'
    ? { scrollIntoView: options => scrolls.push(options) } : null });
  try {
    assert.ok(text(tree.toJSON()).includes('Silver') && text(tree.toJSON()).includes('1.500 điểm'));
    assert.equal(button(tree, 'Lịch sử Check-in'), undefined);
    assert.ok(!s.paths.some(path => path.includes('check-in')));
    await act(async () => button(tree, 'Chi tiêu 12 tháng').props.onClick());
    assert.deepEqual(scrolls, [{ behavior: 'smooth', block: 'start' }]);
    await act(async () => button(tree, 'Chi tiêu 12 tháng').props.onClick());
    assert.equal(scrolls.length, 2, 'Mở lại khi đang ở tab điểm vẫn cuộn xuống chi tiết');
    assert.ok(text(tree.toJSON()).includes('11/2026'));
    assert.match(text(tree.toJSON()), /1\.500\.000\s₫ \/ 5\.000\.000\s₫/);
    assert.equal(tree.root.findByProps({ role: 'progressbar' }).props['aria-valuenow'], 30);
    assert.ok(cells(tree).includes('Voucher dòng 7') && !cells(tree).includes('Voucher dòng 8'));
    await act(async () => button(tree, 'Xem thêm').props.onClick());
    assert.ok(cells(tree).includes('Voucher dòng 11'));
    assert.ok(!text(tree.toJSON()).includes('Giảm 100k thật'));
  } finally { await act(async () => tree.unmount()); }
});

test('Tab Voucher groups matching benefits and expiry dates, shows quantity and exchanges through the API', async () => {
  const s = setup();
  s.voucher = [1, 2, 3, 4, 5].map(i => ({ MaDoi: i, TenUuDai: 'Voucher giảm 50.000đ', GiaTriGiam: 50000, HanSuDung: i < 5 ? '2026-12-30' : '2027-01-05' }))
    .concat({ MaDoi: 6, TenUuDai: 'Voucher giảm 100.000đ', GiaTriGiam: 100000, HanSuDung: '2026-12-30' });
  const tree = await mount();
  try {
    await act(async () => button(tree, 'Voucher').props.onClick());
    const badges = tree.root.findAll(n => typeof n.props?.['aria-label'] === 'string' && n.props['aria-label'].startsWith('Số lượng'));
    assert.deepEqual(badges.map(b => b.props['aria-label']), ['Số lượng 4']);
    assert.ok(text(tree.toJSON()).includes('6 voucher chưa dùng'));
    assert.ok(!text(tree.toJSON()).includes('· 2 loại') && !text(tree.toJSON()).includes('Hạn gần nhất'));
    assert.ok(text(tree.toJSON()).includes('Hạn sử dụng:'));
    assert.deepEqual(tree.root.findAllByType('time').map(text), ['30/12/2026', '30/12/2026', '05/01/2027']);
    assert.equal(tree.root.findAllByType('button').filter(n => text(n).trim() === 'Đổi').at(-1).props.disabled, true);
    await act(async () => tree.root.findAllByType('button').find(n => text(n).trim() === 'Đổi').props.onClick());
    await act(async () => { await button(tree, 'Xác nhận đổi').props.onClick(); });
    assert.deepEqual(s.doi, [{ maUuDai: 1 }]);
    assert.ok(text(tree.toJSON()).includes('500 điểm'));
    assert.ok(text(tree.toJSON()).includes('Mới'));
  } finally { await act(async () => tree.unmount()); }
});

test('Tab Hóa đơn của tôi: 10 hóa đơn mỗi trang, chuyển trang, lọc kênh về trang 1 và mở chi tiết', async () => {
  const s = setup(); const tree = await mount();
  try {
    await act(async () => button(tree, 'Hóa đơn của tôi').props.onClick());
    const soDong = () => tree.root.findAllByType('tr').filter(r => r.findAllByType('td').length).length;
    assert.equal(soDong(), 10);
    assert.deepEqual(s.hoaDonQuery.at(-1), { trang: '1', soDong: '10' });
    assert.ok(text(tree.toJSON()).includes('Hiển thị 1–10 / 23 · Trang 1/3'));
    assert.equal(tree.root.findByProps({ 'aria-label': 'Trang trước' }).props.disabled, true);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Trang sau' }).props.onClick());
    assert.equal(s.hoaDonQuery.at(-1).trang, '2');
    assert.ok(cells(tree).includes('#90') && !cells(tree).includes('#100'));
    await act(async () => tree.root.findAllByType('button').find(n => text(n) === '3').props.onClick());
    assert.equal(soDong(), 3);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Kênh bán' }).props.onChange({ target: { value: 'TaiQuay' } }));
    assert.deepEqual(s.hoaDonQuery.at(-1), { trang: '1', soDong: '10', kenhBan: 'TaiQuay' });
    assert.ok(text(tree.toJSON()).includes('12 hóa đơn khớp bộ lọc'));
    await act(async () => { await tree.root.findAllByType('button').find(n => text(n).trim() === 'Xem').props.onClick(); });
    assert.deepEqual(s.hoaDonDoc, ['/api/ban-goi/hoa-don/100']);
    assert.ok(text(tree.toJSON()).includes('Whey Protein thật'));
  } finally { await act(async () => tree.unmount()); }
});
