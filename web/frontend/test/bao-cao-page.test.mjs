import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

const text = node => typeof node === 'string' ? node : node?.children?.map(text).join('') || '';
const hasButton = (root, name) => root.findAllByType('button').some(button => text(button).includes(name));

test('Màn báo cáo kết nối token, hiện đúng chức năng và bỏ phiên khi đổi tài khoản', async () => {
  const originalFetch = globalThis.fetch;
  const originalDocument = globalThis.document;
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree, disconnectToken;
  try {
    globalThis.document = { body: { style: {} } };
    const { default: BaoCaoPage } = await vite.ssrLoadModule('/src/features/bao-cao/BaoCaoPage.jsx');
    const { AppProvider, useApp, DEMO_ACCOUNTS } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    ({ disconnectToken } = await vite.ssrLoadModule('/src/features/auth-session.js'));
    const { baoCao12ChiNhanh6Thang } = await vite.ssrLoadModule('/src/features/bao-cao/api.js');
    let context;
    function Probe() { context = useApp(); return null; }
    const calls = [];
    const directorToken = 'd'.repeat(40);
    const managerToken = 'm'.repeat(40);
    globalThis.fetch = async (url, { headers } = {}) => {
      const path = new URL(url, 'http://local').pathname;
      calls.push({ path, authorization: headers?.Authorization });
      if (path === '/api/bao-cao/chi-nhanh') return Response.json({ success: true, data: [{ MaCN: 2, TenCN: 'CN02' }] });
      if (path === '/api/bao-cao/session') {
        const director = headers.Authorization === 'Bearer ' + directorToken;
        return Response.json({ data: {
          role: director ? 'GiamDoc' : 'QuanLy', MaNV: director ? 1 : 5, MaCN: 2, HoTen: 'Nhân sự demo', TenCN: 'CN02'
        } });
      }
      if (path === '/api/bao-cao/12-chi-nhanh-6-thang') {
        return Response.json({ success: true, chiNhanh: [] });
      }
      throw new Error('Unexpected path: ' + path);
    };
    await act(async () => {
      tree = TestRenderer.create(React.createElement(AppProvider, null, React.createElement(Probe), React.createElement(BaoCaoPage)));
    });
    async function connect(token) {
      await act(async () => tree.root.findByProps({ id: 'api-token' }).props.onChange({ target: { value: token } }));
      await act(async () => tree.root.findByType('form').props.onSubmit({ preventDefault() {} }));
    }

    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), false);
    assert.deepEqual(calls, []);
    await connect(directorToken);
    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), true);
    assert.equal(hasButton(tree.root, 'Tổng hợp báo cáo'), true);
    assert.deepEqual(await baoCao12ChiNhanh6Thang({ NgayChot: '2026-11-27' }), { success: true, chiNhanh: [] });
    assert.deepEqual(calls, [
      { path: '/api/bao-cao/session', authorization: 'Bearer ' + directorToken },
      { path: '/api/bao-cao/chi-nhanh', authorization: 'Bearer ' + directorToken },
      { path: '/api/bao-cao/12-chi-nhanh-6-thang', authorization: 'Bearer ' + directorToken },
    ]);
    await act(async () => context.setCurrentAccount(DEMO_ACCOUNTS.find(account => account.role === 'QuanLy')));
    assert.equal(hasButton(tree.root, 'Lấp đầy & Doanh thu'), false);
    await connect(managerToken);
    assert.equal(hasButton(tree.root, 'Lấp đầy & Doanh thu'), true);
    assert.equal(hasButton(tree.root, 'So sánh 12 Chi nhánh'), false);
    assert.equal(hasButton(tree.root, 'Tổng hợp báo cáo'), false);
    await act(async () => tree.root.findAllByType('button').find(button => text(button).includes('Hoa hồng tháng')).props.onClick());
    assert.equal(hasButton(tree.root, 'Thực hiện điều chuyển'), false);
  } finally {
    if (tree) await act(async () => tree.unmount());
    disconnectToken?.();
    await vite.close();
    globalThis.fetch = originalFetch;
    globalThis.document = originalDocument;
  }
});


test('Báo cáo shows Vietnamese roles/statuses and formats raw SQL dates without changing API values', async () => {
  const oldFetch = globalThis.fetch, oldDocument = globalThis.document;
  globalThis.document = { body: { style: {} } };
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree, disconnect;
  try {
    const { default: Page } = await vite.ssrLoadModule('/src/features/bao-cao/BaoCaoPage.jsx');
    const { AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    const session = await vite.ssrLoadModule('/src/features/auth-session.js'); disconnect = session.disconnectToken;
    const requests = [];
    const staffMembers = [{ MaNV: 1, HoTen: 'Nhân sự thử', ChucVu: 'KTV_Spa', Sdt: '0901234567', TenChiNhanhHienTai: 'CN 1', NgayBatDauTaiCNHienTai: '2024-01-01T00:00:00.000Z', SoNgayCongTacTaiCN: 100 }];
    const commissions = [{ HoTenPT: 'PT thử', TenChiNhanh: 'CN 1', SoBuoiHoanThanh: 8, TongHoaHong: 1000000 }];
    globalThis.fetch = async (url, options = {}) => {
      const p = new URL(url, 'http://local'); requests.push(p);
      if (p.pathname.endsWith('/chi-nhanh')) return Response.json({ success: true, data: [{ MaCN: 1, TenCN: 'CN 1' }, { MaCN: 2, TenCN: 'CN 2' }] });
      if (p.pathname.endsWith('/identity/session')) return Response.json({ data: { role: options.headers?.Authorization?.includes('director') ? 'GiamDoc' : 'QuanLy', MaNV: 3, MaCN: 1, HoTen: 'Quản lý thử', TenCN: 'CN 1' } });
      if (p.pathname.endsWith('/nhan-su-dieu-chuyen')) return Response.json({ success: true, nhanSuHienTai: staffMembers, lichSuDieuChuyen: [{ HoTenNV: 'Nhân sự thử', ChucVu: 'GiamDoc', NgayBatDau: '2024-01-01T00:00:00.000Z', NgayKetThuc: '2026-11-01', TrangThaiGiaiDoan: 'HienTai' }] });
      if (p.pathname.endsWith('/thiet-bi')) return Response.json({ success: true, danhSachThietBi: [{ MaThietBi: 1, TenChiNhanh: 'CN 1', LoaiThietBi: 'MayTap', TrangThaiHoatDong: 'BaoTri', NgayBaoTriGanNhat: '2026-11-03T00:00:00.000Z', HanBaoTriTiepTheo: '2027-02-10' }], tongHop: {} });
      if (p.pathname.endsWith('/12-chi-nhanh-6-thang')) return Response.json({ success: true, chiNhanh: [{ TenCN: 'CN 1', SoHoaDon: 10001, TongDoanhThu: 1234567890, TyTrongDoanhThuPhanTram: 60.5 }, { TenCN: 'CN 2', SoHoaDon: 999, TongDoanhThu: 765432110, TyTrongDoanhThuPhanTram: 39.5 }] });
      if (p.pathname.endsWith('/hoa-hong-thang')) return Response.json({ success: true, tongHop: commissions });
      if (p.pathname.endsWith('/chinh-sach-hoa-hong')) return Response.json({ success: true, data: [{ MaChinhSach: 1, LoaiGoi: 'GoiPT', TrangThai: 'ChoDuyet', NgayHieuLuc: '2026-12-03T00:00:00.000Z', NgayHetHieuLuc: '2027-03-03' }] });
      throw new Error('Unexpected ' + p.pathname);
    };
    await session.connectToken('manager-token');
    await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Page))); });
    const click = async name => act(async () => tree.root.findAllByType('button').find(n => text(n).trim() === name).props.onClick());
    await click('Nhân sự & Lịch sử'); await click('Tra cứu nhân sự');
    let content = text(tree.toJSON());
    assert.ok(content.includes('Kỹ thuật viên Spa') && content.includes('Giám đốc'));
    assert.ok(content.includes('01/01/2024') && content.includes('01/11/2026'));
    assert.ok(!content.includes('KTV_Spa') && !content.includes('T00:00'));
    const currentStaffTable = () => tree.root.findAllByType('table')[0];
    assert.deepEqual(currentStaffTable().findAllByType('th').map(text), ['Họ tên', 'Chức vụ', 'Số điện thoại', 'Công tác từ']);
    assert.ok(content.includes('CN 1'));
    staffMembers.push({ ...staffMembers[0], MaNV: 2, HoTen: 'Nhân sự hai', TenChiNhanhHienTai: 'CN 2' });
    await click('Tra cứu nhân sự');
    assert.ok(currentStaffTable().findAllByType('th').map(text).includes('Chi nhánh hiện tại'));
    assert.ok(text(currentStaffTable()).includes('CN 1') && text(currentStaffTable()).includes('CN 2'));
    await click('Hoa hồng tháng'); await click('Xem hoa hồng tháng');
    assert.deepEqual(currentStaffTable().findAllByType('th').map(text), ['Huấn luyện viên', 'Số buổi', 'Tổng hoa hồng']);
    commissions.push({ ...commissions[0], TenChiNhanh: 'CN 2' });
    await click('Xem hoa hồng tháng');
    assert.ok(currentStaffTable().findAllByType('th').map(text).includes('Chi nhánh'));
    assert.ok(text(currentStaffTable()).includes('CN 2'));
    for (let i = 0; i < 8; i++) commissions.push({ ...commissions[0], HoTenPT: i === 7 ? 'Đặng Thị Hồng' : `PT ${i}` });
    await click('Xem hoa hồng tháng');
    assert.equal(currentStaffTable().findByType('tbody').findAllByType('tr').length, 5);
    await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm hoa hồng' }).props.onChange({ target: { value: 'dang hong' } }));
    assert.equal(currentStaffTable().findByType('tbody').findAllByType('tr').length, 1);
    assert.ok(text(currentStaffTable()).includes('Đặng Thị Hồng'));
    await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm hoa hồng' }).props.onChange({ target: { value: '' } }));
    await act(async () => tree.root.findByProps({ 'aria-label': 'Tìm hoa hồng: Xem thêm' }).props.onClick());
    assert.equal(currentStaffTable().findByType('tbody').findAllByType('tr').length, 10);
    await click('Thiết bị & Bảo trì'); await click('Xem danh sách thiết bị');
    content = text(tree.toJSON());
    assert.ok(content.includes('Máy tập') && content.includes('Đang bảo trì'));
    assert.ok(content.includes('03/11/2026') && content.includes('10/02/2027'));
    assert.deepEqual(currentStaffTable().findAllByType('th').map(text), ['Thiết bị', 'Trạng thái', 'Bảo trì', 'Ghi chú', 'Thao tác']);
    await click('Chính sách Hoa hồng'); await click('Tải danh sách chính sách');
    content = text(tree.toJSON());
    assert.ok(content.includes('Đang chờ duyệt') && content.includes('Huấn luyện cá nhân'));
    assert.ok(content.includes('03/12/2026') && content.includes('03/03/2027'));
    assert.ok(!content.includes('ChoDuyet') && !content.includes('T00:00'));
    assert.ok(tree.root.findAllByType('select').some(n => n.props.value === 'GoiPT'));
    assert.ok(!tree.root.findAllByType('button').some(n => text(n).trim() === 'Duyệt'));
    await act(async () => { await session.connectToken('director-token'); });
    await click('Chính sách Hoa hồng'); await click('Tải danh sách chính sách');
    assert.ok(tree.root.findAllByType('button').some(n => text(n).trim() === 'Duyệt'));
    assert.ok(!requests.some(p => p.pathname.endsWith('/duyet')), 'rendering approval controls must not approve a policy');
    await click('So sánh 12 Chi nhánh'); await click('So sánh 12 CN');
    const revenue = currentStaffTable();
    assert.ok(text(revenue).includes('10.001'));
    assert.ok(text(revenue).includes('1.234.567.890'));
    assert.ok(text(revenue.findByType('tfoot')).includes('2.000.000.000'));
    assert.ok(text(revenue.findByType('tfoot')).includes('11.000'));
    await click('Hạng Hội viên');
    assert.ok(tree.root.findAllByType('option').some(n => text(n) === 'Toàn hệ thống'));
    assert.ok(!tree.root.findAllByType('option').some(n => text(n).includes('Toàn hệ thống (')));
  } finally {
    if (tree) await act(async () => tree.unmount());
    disconnect?.(); await vite.close(); globalThis.fetch = oldFetch; globalThis.document = oldDocument;
  }
});


test('Empty KPI is explicit; policy search uses displayed names and approval requires preview, blocks duplicate writes and uses Vietnamese feedback', async () => {
  const oldFetch = globalThis.fetch, oldDocument = globalThis.document;
  globalThis.document = { body: { style: {} } };
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree, disconnect, finishWrite, writes = 0;
  try {
    const { default: Page } = await vite.ssrLoadModule('/src/features/bao-cao/BaoCaoPage.jsx');
    const { AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    const session = await vite.ssrLoadModule('/src/features/auth-session.js'); disconnect = session.disconnectToken;
    let status = 'ChoDuyet', loseResponse = false;
    globalThis.fetch = async (url, options = {}) => {
      const path = new URL(url, 'http://local').pathname;
      if (path.endsWith('/identity/session')) return Response.json({ data: { role: 'GiamDoc', MaNV: 1, MaCN: 1, HoTen: 'Giám đốc', TenCN: 'Cơ sở 1' } });
      if (path.endsWith('/chi-nhanh')) return Response.json({ success: true, data: [{ MaCN: 1, TenCN: 'Cơ sở 1' }] });
      if (path.endsWith('/lap-day-doanh-thu')) return Response.json({ success: true, noData: true, kpiLapDay: null, kpiDoanhThu: null });
      if (path.endsWith('/chinh-sach-hoa-hong')) return Response.json({ success: true, data: Array.from({ length: 6 }, (_, i) => ({ MaChinhSach: i + 1, LoaiGoi: 'GoiPT', TenChiNhanh: 'Cơ sở 1', TrangThai: status, HinhThucHoaHong: '10%', NgayHieuLuc: '2026-12-03' })) });
      if (path.endsWith('/duyet')) { writes++; if (loseResponse) throw new TypeError('Lost response'); return new Promise(resolve => { finishWrite = () => { status = 'HieuLuc'; resolve(Response.json({ success: true })); }; }); }
      throw new Error('Unexpected ' + path);
    };
    await session.connectToken('director-token');
    await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Page))); });
    const button = name => tree.root.findAllByType('button').find(n => text(n).trim() === name);
    const click = async name => act(async () => button(name).props.onClick());
    await click('Xem báo cáo');
    assert.match(text(tree.toJSON()), /Không có dữ liệu trong khoảng đã chọn/);
    assert.doesNotMatch(text(tree.toJSON()), /Khách đang tập/);
    await click('Chính sách Hoa hồng'); await click('Tải danh sách chính sách');
    const search = tree.root.findAllByType('input').find(n => n.props.type === 'search');
    await act(async () => search.props.onChange({ target: { value: 'huan luyen ca nhan' } }));
    assert.equal(tree.root.findByType('tbody').findAllByType('tr').length, 5);
    await click('Duyệt'); assert.equal(writes, 0);
    assert.match(text(tree.toJSON()), /Kiểm tra thông tin trước khi xác nhận/);
    const confirm = button('Xác nhận duyệt chính sách');
    await act(async () => {
      const first = confirm.props.onClick(), second = confirm.props.onClick();
      await Promise.resolve(); assert.equal(writes, 1);
      finishWrite(); await Promise.all([first, second]);
    });
    assert.match(text(tree.toJSON()), /Đã duyệt chính sách/);
    assert.doesNotMatch(text(tree.toJSON()), /Xử lý PheDuyet/);
    loseResponse = true;
    await click('Đóng'); await click('Xác nhận ngừng áp dụng chính sách');
    assert.equal(writes, 2);
    assert.match(text(tree.toJSON()), /tạm khóa để tránh gửi trùng/);
    assert.ok(button('Đóng').props.disabled);
    await click('Tải lại dữ liệu để kiểm tra');
    assert.equal(writes, 2, 'recovery only reads the policy list, never repeats the write');
    assert.equal(button('Đóng').props.disabled, false);
    assert.match(text(tree.toJSON()), /Đã tải lại chính sách/);
  } finally { if (tree) await act(async () => tree.unmount()); disconnect?.(); await vite.close(); globalThis.fetch = oldFetch; globalThis.document = oldDocument; }
});

test('CN18 mở chuyên môn KTV Spa, hiển thị lịch đã đặt bảo vệ và hiện lỗi 56213 khi gỡ', async () => {
  const oldFetch = globalThis.fetch, oldDocument = globalThis.document;
  globalThis.document = { body: { style: {} } };
  const vite = await createServer({ server: { middlewareMode: true, hmr: false }, appType: 'custom' });
  let tree, disconnect;
  try {
    const { default: Page } = await vite.ssrLoadModule('/src/features/bao-cao/BaoCaoPage.jsx');
    const { AppProvider } = await vite.ssrLoadModule('/src/context/AppContext.jsx');
    const session = await vite.ssrLoadModule('/src/features/auth-session.js'); disconnect = session.disconnectToken;
    let assignedStone = false;
    globalThis.fetch = async (url, options = {}) => {
      const p = new URL(url, 'http://local');
      if (p.pathname.endsWith('/chi-nhanh')) return Response.json({ success: true, data: [{ MaCN: 1, TenCN: 'CN 1' }] });
      if (p.pathname.endsWith('/identity/session')) return Response.json({ data: { role: 'QuanLy', MaNV: 3, MaCN: 1, HoTen: 'Quản lý thử', TenCN: 'CN 1' } });
      if (p.pathname.endsWith('/nhan-su-dieu-chuyen')) return Response.json({
        success: true,
        nhanSuHienTai: [{ MaNV: 15, HoTen: 'KTV Lan', ChucVu: 'KTV_Spa', Sdt: '0909777222', TenChiNhanhHienTai: 'CN 1', NgayBatDauTaiCNHienTai: '2025-03-01', SoNgayCongTacTaiCN: 200 }],
        lichSuDieuChuyen: [],
      });
      if (p.pathname.endsWith('/nhan-su/15/chuyen-mon-spa') && (!options.method || options.method === 'GET')) {
        return Response.json({
          success: true,
          ktv: { MaKTV: 15, HoTen: 'KTV Lan', TenChiNhanhHienTai: 'CN 1', TrangThaiLamViec: 'DangLamViec' },
          chuyenMon: [
            { MaChuyenMon: 1, TenChuyenMon: 'Massage thư giãn toàn thân', LoaiChuyenMon: 'Spa', DaGanChoKTV: true, SoLichSapToi: 1 },
            { MaChuyenMon: 2, TenChuyenMon: 'Massage đá nóng', LoaiChuyenMon: 'Spa', DaGanChoKTV: assignedStone, SoLichSapToi: 0 },
          ],
          lichBaoVe: [{ MaLichSpa: 501, MaChuyenMon: 1, TenChuyenMon: 'Massage thư giãn toàn thân', NgayHen: '2026-12-15', TenCa: 'Ca 17:00', GioBatDau: '17:00', GioKetThuc: '18:00', TrangThai: 'DaDat' }],
        });
      }
      if (p.pathname.endsWith('/nhan-su/15/chuyen-mon-spa') && options.method === 'POST') {
        const body = JSON.parse(options.body || '{}');
        if (body.HanhDong === 'Go' && Number(body.MaChuyenMon) === 1) {
          return Response.json({
            success: false,
            code: '56213',
            message: 'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.',
            error: { code: '56213', message: 'Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công.' }
          }, { status: 400 });
        }
        assignedStone = body.HanhDong === 'Them';
        return Response.json({ success: true, data: { MaKTV: 15, MaChuyenMon: body.MaChuyenMon, HanhDong: body.HanhDong, ThongBao: 'Đã gán chuyên môn Spa thành công.' } });
      }
      throw new Error('Unexpected ' + p.pathname);
    };
    await session.connectToken('manager-token');
    await act(async () => { tree = TestRenderer.create(React.createElement(AppProvider, { commonAuth: true }, React.createElement(Page))); });
    const click = async name => act(async () => tree.root.findAllByType('button').find(n => text(n).trim() === name).props.onClick());
    await click('Nhân sự & Lịch sử');
    await click('Tra cứu nhân sự');
    await click('Cập nhật chuyên môn Spa');
    let content = text(tree.toJSON());
    assert.match(content, /Điều kiện bảo vệ lịch đã đặt/);
    assert.match(content, /Đang bảo vệ 1 lịch đã đặt sắp tới/);
    assert.match(content, /#501/);
    await click('Gán chuyên môn');
    content = text(tree.toJSON());
    assert.match(content, /Đã gán chuyên môn Spa thành công/);
    assert.match(content, /Massage đá nóngĐang phụ trách/);
    await click('Gỡ chuyên môn');
    content = text(tree.toJSON());
    assert.match(content, /56213/);
    assert.match(content, /Phải xử lý lịch Spa sắp tới trước khi thu hồi phân công/);
  } finally { if (tree) await act(async () => tree.unmount()); disconnect?.(); await vite.close(); globalThis.fetch = oldFetch; globalThis.document = oldDocument; }
});
