import React, { useCallback, useEffect, useMemo, useState } from 'react';
import { createPtApi } from './api.js';

export function vietnamToday() {
  const parts = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Ho_Chi_Minh', year: 'numeric', month: '2-digit', day: '2-digit' }).formatToParts(new Date());
  const values = Object.fromEntries(parts.map(part => [part.type, part.value]));
  return `${values.year}-${values.month}-${values.day}`;
}

function dateOnly(value) { return String(value || '').slice(0, 10); }
function plusDays(date, amount) {
  const value = new Date(`${date}T12:00:00Z`);
  value.setUTCDate(value.getUTCDate() + amount);
  return value.toISOString().slice(0, 10);
}
function dateLabel(value) {
  const date = dateOnly(value);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return '—';
  return new Intl.DateTimeFormat('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric', timeZone: 'UTC' }).format(new Date(`${date}T12:00:00Z`));
}
function timeLabel(value) {
  const text = String(value || '');
  return text.includes('T') ? text.slice(11, 16) : text.slice(0, 5);
}
function count(value) { return Number(value || 0); }
const statusLabels = { DaDat: 'Đã đặt', HoanThanh: 'Hoàn thành', DaHuy: 'Đã hủy' };

function Icon({ name, size = 20 }) {
  const paths = {
    calendar: <><rect x="3" y="5" width="18" height="16" rx="3" /><path d="M16 3v4M8 3v4M3 11h18M8 15h2m4 0h2" /></>,
    activity: <path d="M2 12h5l3-8 4 16 3-8h5" />,
    check: <path d="m5 12 4 4L19 6" />,
    refresh: <><path d="M20 11a8 8 0 1 0-2 6M20 4v7h-7" /></>,
    user: <><circle cx="12" cy="8" r="4" /><path d="M4 21v-2a8 8 0 0 1 16 0v2" /></>,
  };
  return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.7" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">{paths[name] || paths.calendar}</svg>;
}

function useRemote(loader, dependencies) {
  const [state, setState] = useState({ data: null, loading: true, error: null });
  const [version, setVersion] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    setState({ data: null, loading: true, error: null });
    Promise.resolve().then(() => loader(controller.signal)).then(data => {
      if (!controller.signal.aborted) setState({ data, loading: false, error: null });
    }).catch(error => {
      if (!controller.signal.aborted) setState({ data: null, loading: false, error });
    });
    return () => controller.abort();
    // The caller supplies the dependencies of its request.
  }, [...dependencies, version]);
  const reload = useCallback(() => setVersion(value => value + 1), []);
  return { ...state, reload };
}

function Notice({ notice }) {
  if (!notice) return null;
  return <div className={`flh-alert flh-alert-${notice.type}`} role={notice.type === 'error' ? 'alert' : 'status'}>
    {notice.type === 'success' && <Icon name="check" size={18} />}<span>{notice.text}</span>
  </div>;
}

function RemoteState({ resource, empty, children }) {
  if (resource.loading) return <div className="flh-empty" role="status"><span className="flh-spinner" />Đang tải dữ liệu…</div>;
  if (resource.error) return <div className="flh-empty"><p role="alert">{resource.error.message}</p><button className="flh-button flh-button-outline" onClick={resource.reload}>Tải lại</button></div>;
  if (!resource.data?.length) return <div className="flh-empty"><Icon name="calendar" size={28} /><p>{empty}</p></div>;
  return children(resource.data);
}

function Status({ value }) { return <span className={`flh-status flh-status-${value}`}>{statusLabels[value] || value}</span>; }
function Stats({ items }) { return <div className="flh-stats">{items.map(item => <div className="flh-stat" key={item.label}><span>{item.label}</span><strong>{item.value}</strong><small>{item.note}</small></div>)}</div>; }

/**
 * Embed this module in the common React shell. principal must come from verified
 * authentication. The API independently enforces identity and ownership.
 */
export function PtModule({ api: providedApi, apiBaseUrl = '/api/pt', token, fetchImpl, principal, onSignOut, embedded = false }) {
  const api = useMemo(() => providedApi || createPtApi({ baseUrl: apiBaseUrl, token, fetchImpl }), [providedApi, apiBaseUrl, token, fetchImpl]);
  const trainer = principal?.role === 'PT';
  if (!principal || !['PT', 'HoiVien'].includes(principal.role)) return <div className="flh-pt"><div className="flh-alert flh-alert-error" role="alert">Tài khoản chưa có quyền truy cập phần tập luyện.</div></div>;
  const identityKey = trainer ? `PT:${principal.maHLV}` : `HoiVien:${principal.maHV}`;
  if (embedded) return <div className="flh-pt flh-embedded"><div className="flh-main">{trainer ? <TrainerDashboard key={identityKey} api={api} /> : <MemberDashboard key={identityKey} api={api} />}</div></div>;
  return <div className="flh-pt flh-app">
    <aside className="flh-sidebar">
      <a className="flh-brand" href="/" aria-label="FitLife Hub"><span className="flh-brand-mark">F<span>H</span></span><span>FITLIFE <strong>HUB</strong></span></a>
      <span className="flh-nav-label">KHÔNG GIAN CỦA BẠN</span>
      <div className="flh-nav-active" aria-current="page"><Icon name="calendar" /><span>{trainer ? 'Lịch dạy & buổi tập' : 'Lịch tập cá nhân'}</span></div>
      <div className="flh-sidebar-card"><Icon name="activity" size={25} /><p>{trainer ? 'Đồng hành cùng từng bước tiến của học viên.' : 'Dành thời gian cho phiên bản khỏe mạnh hơn của bạn.'}</p><span>PERSONAL TRAINING</span></div>
      <div className="flh-account"><span className="flh-avatar"><Icon name="user" /></span><div><strong>{trainer ? 'Huấn luyện viên' : 'Hội viên'}</strong><span>Tài khoản #{trainer ? principal.maHLV : principal.maHV}</span></div></div>
      {onSignOut && <button className="flh-signout" onClick={onSignOut}>Đổi tài khoản</button>}
    </aside>
    <div className="flh-workspace"><header className="flh-topbar"><span>FitLife Hub <span className="flh-breadcrumb">/ {trainer ? 'Huấn luyện viên' : 'Hội viên'}</span></span><span className="flh-today">{dateLabel(vietnamToday())} · Giờ Việt Nam</span></header>
      <main className="flh-main">{trainer ? <TrainerDashboard key={identityKey} api={api} /> : <MemberDashboard key={identityKey} api={api} />}</main>
      <footer className="flh-page-footer">FITLIFE HUB <span>Từng buổi tập tạo nên thay đổi.</span></footer>
    </div>
  </div>;
}

function MemberDashboard({ api }) {
  const [day, setDay] = useState(vietnamToday());
  const [registrationId, setRegistrationId] = useState('');
  const [slotKey, setSlotKey] = useState('');
  const [notice, setNotice] = useState(null);
  const [busy, setBusy] = useState(false);
  const [range, setRange] = useState({ from: vietnamToday(), to: plusDays(vietnamToday(), 14) });
  const registrations = useRemote(signal => api.get('/dang-ky', signal), [api]);
  const bookings = useRemote(signal => api.get(`/lich-hen?tuNgay=${range.from}&denNgay=${range.to}`, signal), [api, range.from, range.to]);
  const registration = registrations.data?.find(item => String(item.MaDK) === registrationId);
  const slots = useRemote(signal => registrationId && day ? api.get(`/ca-trong?maDK=${registrationId}&ngayTap=${day}`, signal) : Promise.resolve([]), [api, registrationId, day]);
  useEffect(() => { setSlotKey(''); }, [registrationId, day]);
  useEffect(() => {
    if (!registrations.data) return;
    if (!registrations.data.some(item => String(item.MaDK) === registrationId)) setRegistrationId(registrations.data.length ? String(registrations.data[0].MaDK) : '');
  }, [registrations.data, registrationId]);
  const chosenSlot = slots.data?.find(slot => `${slot.MaHLV}-${slot.MaCa}` === slotKey);
  const totalRemaining = registrations.data?.reduce((sum, item) => sum + count(item.SoBuoiConLai), 0) || 0;
  const totalAvailable = registrations.data?.reduce((sum, item) => sum + count(item.SoBuoiKhaDung), 0) || 0;

  function refresh() { registrations.reload(); bookings.reload(); slots.reload(); setSlotKey(''); }
  async function book(event) {
    event.preventDefault();
    if (!chosenSlot || !registration) return;
    setBusy(true); setNotice(null);
    try {
      const result = await api.post('/lich-hen', { maDK: registration.MaDK, maHLV: chosenSlot.MaHLV, maCN: registration.MaCN, ngayTap: day, maCa: chosenSlot.MaCa });
      setNotice({ type: 'success', text: `Đã đặt lịch #${result.MaLichHen} ngày ${dateLabel(day)}, ${timeLabel(chosenSlot.GioBatDau)}. Số buổi còn lại được trừ khi hoàn thành buổi tập.` });
      refresh();
    } catch (error) {
      setNotice({ type: 'error', text: error.message });
      refresh();
    } finally { setBusy(false); }
  }
  async function cancel(booking) {
    setBusy(true); setNotice(null);
    try {
      await api.post(`/lich-hen/${booking.MaLichHen}/huy`, {});
      setNotice({ type: 'success', text: `Đã hủy lịch #${booking.MaLichHen}. Số buổi còn lại giữ nguyên.` });
      refresh();
    } catch (error) { setNotice({ type: 'error', text: error.message }); refresh(); }
    finally { setBusy(false); }
  }

  return <>
    <div className="flh-page-heading"><div><span className="flh-kicker">LỊCH TẬP CÁ NHÂN</span><h1>Sẵn sàng cho buổi tập tiếp theo?</h1><p>Chọn huấn luyện viên và khung giờ phù hợp với bạn.</p></div><button className="flh-button flh-button-outline" onClick={refresh} disabled={busy}><Icon name="refresh" size={17} />Tải lại</button></div>
    <Stats items={[{ label: 'Gói PT đang hoạt động', value: registrations.data?.length ?? '—', note: 'Theo trạng thái đăng ký' }, { label: 'Số buổi còn lại', value: registrations.data ? totalRemaining : '—', note: 'Chưa trừ các lịch đang đặt' }, { label: 'Số buổi khả dụng', value: registrations.data ? totalAvailable : '—', note: 'Còn lại sau các lịch giữ chỗ' }]} />
    <Notice notice={notice} />
    <div className="flh-member-grid">
      <section className="flh-card"><div className="flh-section-heading"><div className="flh-section-icon"><Icon name="calendar" /></div><div><h2>Đặt lịch PT</h2><p>Giờ tập theo giờ Việt Nam</p></div></div>
        {registrations.loading ? <div className="flh-empty" role="status">Đang tải gói PT…</div> : registrations.error ? <div className="flh-empty"><p role="alert">{registrations.error.message}</p><button className="flh-button flh-button-outline" onClick={registrations.reload}>Tải lại</button></div> : !registrations.data?.length ? <div className="flh-empty"><p>Bạn chưa có đăng ký PT đang hoạt động để đặt lịch.</p></div> : <form onSubmit={book} className="flh-form">
          <label htmlFor="registration">Gói tập của bạn</label><select id="registration" value={registrationId} onChange={e => setRegistrationId(e.target.value)} required disabled={busy}>{registrations.data.map(item => <option key={item.MaDK} value={item.MaDK}>{item.TenGoi} · #{item.MaDK} · {item.TenCN || `Chi nhánh ${item.MaCN}`}</option>)}</select>
          {registration && <div className="flh-package-summary"><span>{registration.TenCN || `Chi nhánh ${registration.MaCN}`}</span><strong>{registration.SoBuoiKhaDung} buổi khả dụng</strong></div>}
          <label htmlFor="booking-day">Ngày tập</label><input id="booking-day" type="date" value={day} min={vietnamToday()} onChange={e => setDay(e.target.value)} disabled={busy} required />
          <div className="flh-label-row"><label>Huấn luyện viên & ca trống</label><span>{slots.data?.length || 0} lựa chọn</span></div>
          <RemoteState resource={slots} empty="Chưa có ca trống cho ngày này. Bạn có thể chọn ngày khác.">{rows => <div className="flh-slot-list" role="radiogroup" aria-label="Chọn huấn luyện viên và ca tập">{rows.map(slot => {
            const key = `${slot.MaHLV}-${slot.MaCa}`;
            return <label className={`flh-slot ${slotKey === key ? 'flh-slot-selected' : ''}`} key={key}><input type="radio" name="slot" value={key} checked={slotKey === key} onChange={() => setSlotKey(key)} disabled={busy || count(registration?.SoBuoiKhaDung) <= 0} /><span className="flh-slot-text"><strong>{slot.HoTen || `PT ${slot.MaHLV}`}</strong><span>{slot.HangHLV} · {slot.TenCa}</span></span><span className="flh-slot-time">{timeLabel(slot.GioBatDau)}<small>{timeLabel(slot.GioKetThuc)}</small></span></label>;
          })}</div>}</RemoteState>
          <button className="flh-button flh-button-primary flh-button-wide" disabled={busy || !chosenSlot || !registration || count(registration.SoBuoiKhaDung) <= 0}>{busy ? 'Đang xử lý…' : 'Xác nhận đặt lịch'}</button>
          <p className="flh-help">Đặt lịch chỉ giữ chỗ. Hủy lịch cần thực hiện trước giờ bắt đầu ít nhất 2 giờ.</p>
        </form>}
      </section>
      <section className="flh-card"><div className="flh-section-heading"><div><h2>Lịch hẹn của bạn</h2><p>Theo dõi trạng thái và các buổi đã đặt</p></div></div>
        <div className="flh-date-range"><label>Từ ngày<input type="date" value={range.from} max={range.to} disabled={busy} onChange={e => e.target.value && setRange(current => ({ ...current, from: e.target.value }))} /></label><label>Đến ngày<input type="date" value={range.to} min={range.from} disabled={busy} onChange={e => e.target.value && setRange(current => ({ ...current, to: e.target.value }))} /></label></div>
        <RemoteState resource={bookings} empty="Chưa có lịch hẹn trong khoảng ngày này.">{rows => <div className="flh-booking-list">{rows.map(booking => <article className="flh-booking" key={booking.MaLichHen}><div className="flh-booking-date"><strong>{dateOnly(booking.NgayTap).slice(8, 10)}</strong><span>THÁNG {dateOnly(booking.NgayTap).slice(5, 7)}</span></div><div className="flh-booking-main"><div className="flh-booking-top"><strong>{booking.HoTenHLV || `PT ${booking.MaHLV}`}</strong><Status value={booking.TrangThai} /></div><p>{timeLabel(booking.GioBatDau)} – {timeLabel(booking.GioKetThuc)} · {booking.TenCa}</p><span>{booking.TenCN || `Chi nhánh ${booking.MaCN}`} · Lịch #{booking.MaLichHen} · {dateLabel(booking.NgayTap)}</span>{booking.TrangThai === 'DaDat' && <button className="flh-text-button flh-text-danger" onClick={() => cancel(booking)} disabled={busy}>Hủy lịch</button>}</div></article>)}</div>}</RemoteState>
      </section>
    </div>
  </>;
}

function TrainerDashboard({ api }) {
  const [day, setDay] = useState(vietnamToday());
  const [selectedId, setSelectedId] = useState(null);
  const [completionPatch, setCompletionPatch] = useState(null);
  const [notice, setNotice] = useState(null);
  const [busy, setBusy] = useState(false);
  const [content, setContent] = useState('');
  const [progress, setProgress] = useState('');
  const schedule = useRemote(signal => day ? api.get(`/lich-day?ngayTap=${day}`, signal) : Promise.resolve([]), [api, day]);
  const row = schedule.data?.find(item => item.MaLichHen === selectedId);
  const selected = row && completionPatch?.MaLichHen === row.MaLichHen ? { ...row, ...completionPatch } : row;
  const completed = schedule.data?.filter(item => item.TrangThai === 'HoanThanh').length || 0;
  const waiting = schedule.data?.filter(item => item.TrangThai === 'DaDat').length || 0;
  function select(booking) { setSelectedId(booking.MaLichHen); setContent(booking.NoiDungTap || ''); setProgress(booking.GhiChuTienDo || ''); }
  function changeDay(value) { setDay(value); setSelectedId(null); setCompletionPatch(null); setNotice(null); }
  async function complete(event) {
    event.preventDefault();
    if (!selected) return;
    setBusy(true); setNotice(null);
    try {
      const result = await api.post(`/lich-hen/${selected.MaLichHen}/hoan-thanh`, { noiDungTap: content || null, ghiChuTienDo: progress || null });
      setCompletionPatch(result);
      setNotice({ type: 'success', text: `Đã hoàn thành buổi #${result.MaBuoiTap}. Đăng ký còn ${result.SoBuoiConLai} buổi. Bạn có thể nhập InBody cho buổi vừa hoàn thành.` });
      schedule.reload();
    } catch (error) { setNotice({ type: 'error', text: error.message }); schedule.reload(); }
    finally { setBusy(false); }
  }
  return <>
    <div className="flh-page-heading"><div><span className="flh-kicker">KHÔNG GIAN HUẤN LUYỆN VIÊN</span><h1>Một ngày tập luyện hiệu quả.</h1><p>Xem lịch dạy, xác nhận buổi tập và cập nhật InBody.</p></div><label className="flh-heading-date">Ngày xem lịch<input type="date" value={day} onChange={e => e.target.value && changeDay(e.target.value)} disabled={busy} /></label></div>
    <Stats items={[{ label: 'Lịch trong ngày', value: schedule.data?.length ?? '—', note: dateLabel(day) }, { label: 'Buổi đang chờ', value: schedule.data ? waiting : '—', note: 'Đã đặt lịch với bạn' }, { label: 'Đã hoàn thành', value: schedule.data ? completed : '—', note: 'Có thể nhập InBody' }]} />
    <Notice notice={notice} />
    <div className="flh-trainer-grid"><section className="flh-card"><div className="flh-section-heading"><div><h2>Lịch dạy của bạn</h2><p>{dateLabel(day)} · Giờ Việt Nam</p></div><button className="flh-icon-button" aria-label="Tải lại lịch dạy" onClick={schedule.reload} disabled={busy}><Icon name="refresh" /></button></div>
      <RemoteState resource={schedule} empty="Bạn chưa có lịch dạy trong ngày này.">{rows => <div className="flh-session-list">{rows.map(booking => <article className={`flh-session ${selectedId === booking.MaLichHen ? 'flh-session-active' : ''}`} key={booking.MaLichHen}><div className="flh-session-time"><strong>{timeLabel(booking.GioBatDau)}</strong><span>{timeLabel(booking.GioKetThuc)}</span></div><div className="flh-session-main"><div className="flh-booking-top"><strong>{booking.HoTenHoiVien || `Hội viên ${booking.MaHV}`}</strong><Status value={booking.TrangThai} /></div><p>{booking.TenCa} · Chi nhánh {booking.MaCN}</p><span>Đăng ký #{booking.MaDK} · Còn {booking.SoBuoiConLai} buổi</span>{['DaDat', 'HoanThanh'].includes(booking.TrangThai) && <button className="flh-text-button" disabled={busy} onClick={() => select(booking)}>{booking.TrangThai === 'DaDat' ? 'Xác nhận hoàn thành' : 'Xem / nhập InBody'}</button>}</div></article>)}</div>}</RemoteState>
    </section>
    <section className="flh-card flh-detail-card"><div className="flh-section-heading"><div className="flh-section-icon"><Icon name="activity" /></div><div><h2>{selected?.TrangThai === 'HoanThanh' ? 'Chỉ số InBody' : 'Chi tiết buổi tập'}</h2><p>{selected ? `${selected.HoTenHoiVien || `Hội viên ${selected.MaHV}`} · Lịch #${selected.MaLichHen}` : 'Chọn một buổi trong lịch dạy'}</p></div></div>
      {!selected ? <div className="flh-detail-empty"><Icon name="activity" size={42} /><h3>Đồng hành cùng học viên</h3><p>Chọn một buổi tập để xác nhận hoàn thành hoặc cập nhật chỉ số cơ thể.</p></div> : selected.TrangThai === 'DaDat' ? <form className="flh-form" onSubmit={complete} key={selected.MaLichHen}><div className="flh-complete-info"><Status value={selected.TrangThai} /><span>{timeLabel(selected.GioBatDau)} – {timeLabel(selected.GioKetThuc)}</span></div><label htmlFor="workout-content">Nội dung tập <span className="flh-optional">(tùy chọn)</span></label><textarea id="workout-content" rows={3} maxLength={500} value={content} onChange={e => setContent(e.target.value)} disabled={busy} placeholder="Các bài tập đã thực hiện…" /><label htmlFor="workout-progress">Ghi chú tiến độ <span className="flh-optional">(tùy chọn)</span></label><textarea id="workout-progress" rows={3} maxLength={500} value={progress} onChange={e => setProgress(e.target.value)} disabled={busy} placeholder="Kỹ thuật, mức tạ hoặc tiến bộ của học viên…" /><div className="flh-info">Xác nhận sẽ hoàn thành buổi tập và trừ 1 buổi trong đăng ký của học viên.</div><button className="flh-button flh-button-primary flh-button-wide" disabled={busy}>{busy ? 'Đang xác nhận…' : 'Xác nhận hoàn thành buổi tập'}</button></form> : selected.TrangThai === 'HoanThanh' && selected.MaBuoiTap ? <InBodyEditor api={api} session={selected} key={selected.MaBuoiTap} onBusyChange={setBusy} /> : <div className="flh-empty">Buổi tập chưa sẵn sàng để nhập InBody. Vui lòng tải lại lịch.</div>}
    </section></div>
  </>;
}

const emptyMeasure = () => ({ ngayDo: vietnamToday(), chieuCao: '', canNang: '', tyLeMoPBF: '', khoiLuongCoSMM: '', ghiChu: '' });
function measureValues(row) { return { ngayDo: dateOnly(row.NgayDo), chieuCao: String(row.ChieuCao), canNang: String(row.CanNang), tyLeMoPBF: String(row.TyLeMo_PBF), khoiLuongCoSMM: String(row.KhoiLuongCo_SMM), ghiChu: row.GhiChu || '' }; }

function InBodyEditor({ api, session, onBusyChange }) {
  const records = useRemote(signal => api.get(`/buoi-tap/${session.MaBuoiTap}/inbody`, signal), [api, session.MaBuoiTap]);
  const [selectedId, setSelectedId] = useState(null);
  const [values, setValues] = useState(emptyMeasure);
  const [bmi, setBmi] = useState(null);
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState(null);
  const [needsReload, setNeedsReload] = useState(false);
  useEffect(() => {
    if (!records.data || selectedId !== null) return;
    const first = records.data[0];
    setSelectedId(first ? String(first.MaInBody) : '');
    if (first) { setValues(measureValues(first)); setBmi(first.BMI); }
  }, [records.data, selectedId]);

  function select(id) {
    const row = records.data?.find(item => String(item.MaInBody) === id);
    setSelectedId(id); setValues(row ? measureValues(row) : emptyMeasure()); setBmi(row?.BMI ?? null); setNotice(null);
  }
  function update(field, value) { setValues(current => ({ ...current, [field]: value })); setBmi(null); }
  async function save(event) {
    event.preventDefault();
    setBusy(true); onBusyChange(true); setNotice(null);
    try {
      const body = { ...values, maHV: session.MaHV };
      const path = `/buoi-tap/${session.MaBuoiTap}/inbody`;
      const result = selectedId ? await api.put(`${path}/${selectedId}`, body) : await api.post(path, body);
      setSelectedId(String(result.MaInBody)); setBmi(result.BMI);
      setNotice({ type: 'success', text: `Đã ${result.ThaoTac === 'CapNhat' ? 'cập nhật' : 'lưu'} lần đo #${result.MaInBody}. Số buổi còn lại giữ nguyên.` });
      records.reload();
    } catch (error) {
      setNotice({ type: 'error', text: error.message });
      if (!error.status || error.status >= 500) setNeedsReload(true);
    }
    finally { setBusy(false); onBusyChange(false); }
  }
  return <div><div className="flh-complete-info"><Status value="HoanThanh" /><span>Buổi tập #{session.MaBuoiTap}</span></div><Notice notice={notice} />
    {needsReload && <button className="flh-button flh-button-outline flh-button-wide" onClick={() => { setSelectedId(null); records.reload(); setNeedsReload(false); }} disabled={busy}>Tải lại các lần đo để kiểm tra</button>}
    {records.loading && selectedId === null ? <div className="flh-empty" role="status">Đang tải lần đo…</div> : records.error ? <div className="flh-empty"><p role="alert">{records.error.message}</p><button className="flh-button flh-button-outline" onClick={records.reload}>Tải lại</button></div> : <form onSubmit={save} className="flh-form">
      <div className="flh-label-row"><label htmlFor="measure-id">Lần đo</label><button type="button" className="flh-text-button" onClick={() => select('')} disabled={busy || records.loading || needsReload}>Thêm lần đo</button></div>
      <select id="measure-id" value={selectedId || ''} onChange={e => select(e.target.value)} disabled={busy || records.loading || needsReload}><option value="">Lần đo mới</option>{records.data?.map(row => <option value={row.MaInBody} key={row.MaInBody}>#{row.MaInBody} · {dateLabel(row.NgayDo)}</option>)}</select>
      <label htmlFor="measure-date">Ngày đo</label><input id="measure-date" type="date" value={values.ngayDo} required disabled={busy} onChange={e => update('ngayDo', e.target.value)} />
      <div className="flh-measures-grid">{[{ field: 'chieuCao', label: 'Chiều cao', unit: 'cm' }, { field: 'canNang', label: 'Cân nặng', unit: 'kg' }, { field: 'tyLeMoPBF', label: 'Tỷ lệ mỡ PBF', unit: '%' }, { field: 'khoiLuongCoSMM', label: 'Khối lượng cơ SMM', unit: 'kg' }].map(item => <label key={item.field} htmlFor={`measure-${item.field}`}>{item.label}<span className="flh-unit-input"><input id={`measure-${item.field}`} type="number" inputMode="decimal" min="0.01" max="999.99" step="0.01" required value={values[item.field]} onChange={e => update(item.field, e.target.value)} disabled={busy} /><span>{item.unit}</span></span></label>)}</div>
      <label htmlFor="measure-note">Ghi chú <span className="flh-optional">(tùy chọn)</span></label><textarea id="measure-note" rows={2} maxLength={255} value={values.ghiChu} onChange={e => update('ghiChu', e.target.value)} disabled={busy} />
      <div className="flh-bmi"><div><span>BMI</span><p>{bmi === null ? 'Cập nhật khi lưu kết quả đo' : 'Kết quả từ lần lưu gần nhất'}</p></div><strong>{bmi === null ? '—' : Number(bmi).toFixed(2)}</strong></div>
      <button className="flh-button flh-button-primary flh-button-wide" disabled={busy || records.loading || selectedId === null || needsReload}>{busy ? 'Đang lưu…' : selectedId ? 'Lưu thay đổi InBody' : 'Lưu lần đo InBody'}</button>
    </form>}
  </div>;
}
