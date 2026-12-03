// Bổ sung kiểm thử sáu nhóm PT còn thiếu; dùng cùng seed, trình duyệt và cookie của runner chính.
import assert from 'node:assert/strict';

export async function verifyPtExtensions(ctx) {
  const { memberA, memberB, ptA, ptB, a, b, day, session, schedule, ptId,
    identities, login, api, denied, query, note, state, capture, posted } = ctx;
  const [nam, thang] = day.split('-').map(Number);
  const period = `nam=${nam}&thang=${thang}&ngayBaoCao=${day}`;
  const baseState = await state(schedule, 'Trước kiểm thử chức năng PT bổ sung');

  const profiles = await api(memberA, `/pt/ho-so?maCN=${a.MaCN}&ngayTap=${day}`);
  assert.equal(profiles.status, 200, JSON.stringify(profiles.body));
  const ownProfile = profiles.body.data.find(p => p.MaHLV === ptId);
  assert.ok(ownProfile && ownProfile.HangHLV && ownProfile.TenCN);
  assert.equal(ownProfile.MaCN, a.MaCN); assert.equal(ownProfile.TrangThai, 'DangLamViec');
  const profileSql = await query('Hồ sơ PT theo công tác ngày được chọn', `EXEC dbo.sp_TraCuuHoSoPT @MaCN=@branch,@NgayTap=@day;`, { branch: a.MaCN, day });
  assert.deepEqual(profiles.body.data.map(p => p.MaHLV), profileSql.map(p => p.MaHLV));
  await memberA.getByTestId(`profile-${ptId}`).filter({ hasText: ownProfile.HangHLV }).waitFor();
  await capture(memberA, '06-ho-so-pt');
  await note('Hồ sơ PT thật hiển thị tên, hạng, trạng thái và chi nhánh theo ngày; không phụ thuộc ca còn trống');

  const content = 'Giáo án đã sửa sau hoàn thành: squat 3 hiệp';
  const progress = 'Tiến độ đã sửa: tăng 2 lần lặp, giữ kỹ thuật';
  await ptA.getByTestId('progress-edit').click();
  await ptA.getByTestId('progress-content').fill(content);
  await ptA.getByTestId('progress-note').fill(progress);
  await posted(ptA, ptA.getByTestId('progress-save'), `/pt/buoi-tap/${session}/tien-do`, 'PUT');
  const [savedProgress] = await query('Giáo án/tiến độ sau sửa qua UI', 'SELECT NoiDungTap,GhiChuTienDo FROM dbo.CHI_TIET_BUOI_TAP WHERE MaBuoiTap=@session;', { session });
  assert.deepEqual(savedProgress, { NoiDungTap: content, GhiChuTienDo: progress });
  assert.deepEqual(await state(schedule, 'Sửa tiến độ không trừ thêm buổi hoặc ghi thêm hoa hồng'), baseState);
  await denied(ptB, `/pt/buoi-tap/${session}/tien-do`, 'PUT', { noiDungTap: 'Sai PT' }, 403, '58033');
  await denied(memberA, `/pt/buoi-tap/${session}/tien-do`, 'PUT', {}, 403);
  await capture(ptA, '07-sua-tien-do');
  await note('Sửa tiến độ sau hoàn thành qua React/SQL; giữ buổi, lần đo, hoa hồng; chặn PT khác và hội viên');

  const beforeRating = await api(ptA, `/pt/hieu-suat?${period}`);
  assert.equal(beforeRating.status, 200, JSON.stringify(beforeRating.body));
  assert.equal(Number(beforeRating.body.data.tongHop.SoBuoiHoanThanhThang), 1);
  assert.equal(beforeRating.body.data.tongHop.DiemTrungBinhThang, null);
  assert.equal(beforeRating.body.data.tongHop.DiemKPI90Ngay, null);
  await ptA.getByTestId('pt-subtab-1').click();
  await ptA.getByTestId('performance-month').selectOption(String(thang));
  await ptA.getByTestId('performance-year').fill(String(nam));
  await ptA.getByTestId('performance-date').fill(day);
  await posted(ptA, ptA.getByTestId('performance-apply'), '/pt/hieu-suat', 'GET');
  await ptA.getByTestId('performance-summary').filter({ hasText: 'Chưa có đánh giá' }).waitFor();
  const rating = await api(memberA, `/buoi-tap/${session}/danh-gia`, 'POST', { soSao: 5, nhanXet: 'Kiểm thử tích hợp PT: hướng dẫn rõ ràng' });
  assert.equal(rating.status, 201, JSON.stringify(rating.body));
  await query('Đánh giá thật qua API dùng thủ tục của Vỹ', `SELECT dg.MaBuoiTap,l.MaHV,dg.SoSao
    FROM dbo.DANH_GIA_PT dg JOIN dbo.CHI_TIET_BUOI_TAP b ON b.MaBuoiTap=dg.MaBuoiTap
    JOIN dbo.LICH_HEN_PT l ON l.MaLichHen=b.MaLichHen WHERE dg.MaBuoiTap=@session;`, { session });
  const monthly = await posted(ptA, ptA.getByTestId('performance-apply'), '/pt/hieu-suat', 'GET');
  assert.equal(monthly.tongHop.DiemTrungBinhThang, 5); assert.equal(monthly.tongHop.DiemKPI90Ngay, 5);
  assert.equal(Number(monthly.tongHop.TongHoaHongThang), Number(baseState.TienHoaHong));
  assert.equal(Number(monthly.theoChiNhanh.find(r => r.MaCN === a.MaCN).TongHoaHong), Number(baseState.TienHoaHong));
  const [aggregate] = await query('Đối soát hiệu suất tháng và KPI 90 ngày', `EXEC dbo.sp_XemHieuSuatCaNhanPT @MaHLV=@pt,@Nam=@year,@Thang=@month,@NgayBaoCao=@day;`, { pt: ptId, year: nam, month: thang, day });
  assert.equal(Number(monthly.tongHop.TongHoaHongThang), Number(aggregate.TongHoaHongThang));
  assert.equal(monthly.tongHop.DiemKPI90Ngay, aggregate.DiemKPI90Ngay);
  await capture(ptA, '08-hieu-suat-ca-nhan');
  const earlier = new Date(day + 'T00:00:00Z'); earlier.setUTCDate(earlier.getUTCDate() - 90);
  await ptA.getByTestId('performance-date').fill(earlier.toISOString().slice(0, 10));
  const separateKpi = await posted(ptA, ptA.getByTestId('performance-apply'), '/pt/hieu-suat', 'GET');
  assert.equal(separateKpi.tongHop.DiemTrungBinhThang, 5); assert.equal(separateKpi.tongHop.DiemKPI90Ngay, null);
  await ptA.getByTestId('performance-year').fill(String(nam - 1));
  const emptyMonth = await posted(ptA, ptA.getByTestId('performance-apply'), '/pt/hieu-suat', 'GET');
  assert.equal(Number(emptyMonth.tongHop.SoBuoiHoanThanhThang), 0); assert.equal(Number(emptyMonth.tongHop.TongHoaHongThang), 0);
  assert.equal(emptyMonth.tongHop.DiemTrungBinhThang, null);
  await denied(ptA, `/pt/hieu-suat?${period}&maHLV=${identities[3].id}`, 'GET', undefined, 400);
  await denied(ptA, `/pt/hieu-suat?nam=${nam}&thang=13`, 'GET', undefined, 400);
  await denied(memberA, `/pt/hieu-suat?${period}`, 'GET', undefined, 403);
  await note('CN09 lấy số thật, đổi kỳ truy vấn thật; điểm tháng/KPI độc lập, NULL khi chưa đánh giá; không giả mã PT');

  await ptA.getByTestId('pt-subtab-2').click();
  await ptA.getByTestId('students-date').fill(day);
  const students = await posted(ptA, ptA.getByTestId('students-apply'), '/pt/hoc-vien', 'GET');
  const student = students.find(r => r.MaDK === a.MaDK);
  assert.ok(student); assert.equal(student.MaHV, a.MaHV); assert.equal(student.SoBuoiConLai, 11);
  assert.equal(Number(student.SoBuoiKhaDung), 11); assert.equal(student.GhiChuTienDoGanNhat, progress);
  await ptA.getByTestId(`student-expand-${a.MaDK}`).click();
  await ptA.getByTestId(`student-details-${a.MaDK}`).filter({ hasText: progress }).waitFor();
  const others = await api(ptB, `/pt/hoc-vien?ngayXem=${day}`);
  assert.equal(others.status, 200); assert.ok(!others.body.data.some(r => r.MaDK === a.MaDK));
  await query('Danh sách học viên đúng quan hệ PT và đăng ký', `EXEC dbo.sp_XemHocVienPT @MaHLV=@pt,@NgayXem=@day;`, { pt: ptId, day });
  await capture(ptA, '09-hoc-vien-phu-trach');
  await note('CN10 đúng PT, số buổi còn/khả dụng và tiến độ mới nhất; PT khác không đọc được danh sách này');

  await memberA.getByRole('button', { name: 'Mục tiêu tập luyện', exact: true }).click();
  await memberA.getByTestId('goals-inbody').filter({ hasText: '68' }).waitFor();
  await memberA.getByTestId('goal-type').selectOption('Giảm mỡ');
  await memberA.getByTestId('goal-weight').fill('65.5');
  await memberA.getByTestId('goal-deadline').fill(day);
  const goal = await posted(memberA, memberA.getByTestId('goal-submit'), '/pt/muc-tieu', 'POST', 201);
  assert.equal(goal.MaHV, a.MaHV); assert.equal(goal.TrangThai, 'DangThucHien');
  const goalId = goal.MaMucTieu;
  async function goalState(label, expected) {
    const [row] = await query(label, 'SELECT MaMucTieu,MaHV,CanNangMucTieu,TrangThai FROM dbo.MUC_TIEU_TAP_LUYEN WHERE MaMucTieu=@goal;', { goal: goalId });
    assert.equal(row.MaHV, a.MaHV); assert.equal(row.TrangThai, expected);
    assert.deepEqual(await state(schedule, label + ': giữ buổi/hoa hồng'), baseState);
    return row;
  }
  assert.equal((await goalState('Tạo mục tiêu qua UI', 'DangThucHien')).CanNangMucTieu, 65.5);
  await memberA.getByTestId(`goal-edit-${goalId}`).click();
  await memberA.getByTestId('goal-weight').fill('64');
  await memberA.getByTestId('goal-status').selectOption('DatDuoc');
  await posted(memberA, memberA.getByTestId('goal-submit'), `/pt/muc-tieu/${goalId}`, 'PUT');
  assert.equal((await goalState('Hội viên tự đánh dấu đạt, không suy từ InBody', 'DatDuoc')).CanNangMucTieu, 64);
  await memberA.getByTestId(`goal-edit-${goalId}`).click();
  await memberA.getByTestId('goal-status').selectOption('Huy');
  await posted(memberA, memberA.getByTestId('goal-submit'), `/pt/muc-tieu/${goalId}`, 'PUT');
  await goalState('Hủy mục tiêu qua UI', 'Huy');
  const goalBody = { loaiMucTieu: 'Giảm mỡ', canNangMucTieu: 63, hanHoanThanh: day, trangThai: 'DatDuoc' };
  await denied(memberB, `/pt/muc-tieu/${goalId}`, 'PUT', goalBody, 404, '58403');
  await denied(ptA, '/pt/muc-tieu', 'GET', undefined, 403);
  await denied(memberA, '/pt/muc-tieu', 'POST', { ...goalBody, maHV: b.MaHV }, 400);
  await denied(memberA, '/pt/muc-tieu', 'POST', { ...goalBody, canNangMucTieu: -1 }, 400);
  await denied(memberA, '/pt/muc-tieu', 'POST', { ...goalBody, hanHoanThanh: '2026-02-30' }, 400);
  await memberA.getByTestId('goal-new').click();
  await memberA.getByTestId('goal-type').selectOption('Giữ dáng');
  const optional = await posted(memberA, memberA.getByTestId('goal-submit'), '/pt/muc-tieu', 'POST', 201);
  assert.equal(optional.CanNangMucTieu, null); assert.equal(optional.HanHoanThanh, null);
  await memberB.getByRole('button', { name: 'Mục tiêu tập luyện', exact: true }).click();
  const foreignGoals = await api(memberB, '/pt/muc-tieu');
  assert.equal(foreignGoals.status, 200); assert.ok(!foreignGoals.body.data.mucTieu.some(g => g.MaMucTieu === goalId));
  assert.equal(foreignGoals.body.data.inBodyGanNhat, null);
  await query('Mục tiêu riêng hội viên và InBody gần nhất', `EXEC dbo.sp_XemMucTieuTapLuyen @MaHV=@member;`, { member: a.MaHV });
  await capture(memberA, '10-muc-tieu-tap-luyen');
  await note('CN20 tạo/sửa/đạt/hủy, trường tùy chọn NULL, đối chiếu InBody thật, chặn truy cập chéo và dữ liệu sai');

  const managerPage = await login(identities[4], 'Báo Cáo & Phân Tích');
  const directorPage = await login(identities[5], 'Báo Cáo & Phân Tích');
  for (const page of [managerPage, directorPage]) {
    await page.getByRole('button', { name: 'Hiệu suất HLV', exact: true }).click();
    await page.getByTestId('manager-performance-month').selectOption(String(thang));
    await page.getByTestId('manager-performance-year').fill(String(nam));
    await page.getByTestId('manager-performance-date').fill(day);
  }
  const branchResult = await posted(managerPage, managerPage.getByTestId('manager-performance-apply'), '/pt/hieu-suat-chi-nhanh', 'GET');
  const managerRow = branchResult.find(r => r.MaHLV === ptId);
  assert.ok(managerRow); assert.equal(managerRow.MaCNBaoCao, a.MaCN);
  assert.equal(managerRow.DiemTrungBinhThang, 5); assert.equal(managerRow.DiemKPI90Ngay, 5);
  assert.equal(Number(managerRow.TongHoaHongThang), Number(baseState.TienHoaHong));
  const [branchOther] = await query('Chi nhánh khác để thử giới hạn quản lý', 'SELECT TOP(1) MaCN FROM dbo.CHI_NHANH WHERE MaCN<>@branch AND TrangThai=N\'HoatDong\' ORDER BY MaCN;', { branch: a.MaCN });
  assert.ok(branchOther);
  await denied(managerPage, `/pt/hieu-suat-chi-nhanh?maCN=${branchOther.MaCN}&${period}`, 'GET', undefined, 403);
  await denied(memberA, `/pt/hieu-suat-chi-nhanh?maCN=${a.MaCN}&${period}`, 'GET', undefined, 403);
  await denied(managerPage, `/pt/hieu-suat?${period}`, 'GET', undefined, 403);
  await directorPage.getByTestId('manager-performance-branch').selectOption(String(a.MaCN));
  const directorResult = await posted(directorPage, directorPage.getByTestId('manager-performance-apply'), '/pt/hieu-suat-chi-nhanh', 'GET');
  assert.deepEqual(directorResult, branchResult);
  const other = await api(directorPage, `/pt/hieu-suat-chi-nhanh?maCN=${branchOther.MaCN}&${period}`);
  assert.equal(other.status, 200); assert.ok(other.body.data.every(r => r.MaCNBaoCao === branchOther.MaCN));
  await query('Đối soát CN08 bằng người xem SQL thật', `EXEC dbo.sp_XemHieuSuatPTChiNhanh @MaNguoiXem=@manager,@MaCN=@branch,@Nam=@year,@Thang=@month,@NgayBaoCao=@day;`, { manager: identities[4].id, branch: a.MaCN, year: nam, month: thang, day });
  await managerPage.getByTestId('manager-performance-table').filter({ hasText: managerRow.HoTen }).waitFor();
  await capture(managerPage, '11-hieu-suat-chi-nhanh');
  await note('CN08 mở qua đăng nhập chung, quản lý đúng chi nhánh; giám đốc chọn chi nhánh, số tháng/KPI/hoa hồng khớp SQL');
  const permissions = await query('Quyền SQL service PT bổ sung trong CSDL thử', `
    CREATE USER pt_browser_service WITHOUT LOGIN;
    ALTER ROLE flh_task8_service_pt ADD MEMBER pt_browser_service;
    EXECUTE AS USER=N'pt_browser_service';
    BEGIN TRY
      SELECT HAS_PERMS_BY_NAME(N'dbo.sp_TraCuuHoSoPT',N'OBJECT',N'EXECUTE') HoSo,
        HAS_PERMS_BY_NAME(N'dbo.sp_CapNhatTienDoBuoiPT',N'OBJECT',N'EXECUTE') TienDo,
        HAS_PERMS_BY_NAME(N'dbo.sp_XemHieuSuatCaNhanPT',N'OBJECT',N'EXECUTE') CaNhan,
        HAS_PERMS_BY_NAME(N'dbo.sp_XemHieuSuatPTChiNhanh',N'OBJECT',N'EXECUTE') ChiNhanh,
        HAS_PERMS_BY_NAME(N'dbo.sp_XemHocVienPT',N'OBJECT',N'EXECUTE') HocVien,
        HAS_PERMS_BY_NAME(N'dbo.sp_LuuMucTieuTapLuyen',N'OBJECT',N'EXECUTE') LuuMucTieu,
        HAS_PERMS_BY_NAME(N'dbo.sp_XemMucTieuTapLuyen',N'OBJECT',N'EXECUTE') XemMucTieu,
        HAS_PERMS_BY_NAME(N'dbo.CHI_TIET_BUOI_TAP',N'OBJECT',N'UPDATE') SuaTrucTiep,
        HAS_PERMS_BY_NAME(N'dbo.MUC_TIEU_TAP_LUYEN',N'OBJECT',N'INSERT') ThemTrucTiep;
      REVERT;
    END TRY BEGIN CATCH REVERT; THROW; END CATCH;`);
  assert.deepEqual(permissions[0], { HoSo: 1, TienDo: 1, CaNhan: 1, ChiNhanh: 1, HocVien: 1,
    LuuMucTieu: 1, XemMucTieu: 1, SuaTrucTiep: 0, ThemTrucTiep: 0 });
  await note('Role SQL service được thực thi đủ bảy SP bổ sung và không có quyền sửa/thêm trực tiếp bảng');
}
