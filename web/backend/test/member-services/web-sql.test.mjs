import assert from 'node:assert/strict';
import { test } from 'node:test';
import { mkdir, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import React from '../../../frontend/node_modules/react/index.js';
import TestRenderer,{ act } from '../../../frontend/node_modules/react-test-renderer/index.js';
import {createWebFixture} from './web-fixture.mjs';

function assertExpiredOnVietnamDate(expiryDate, currentUtc) {
  // SQL DATE được driver trả dưới dạng 00:00 UTC; so sánh ngày, không xét đủ 24 giờ.
  const expiryDay = new Date(expiryDate).toISOString().slice(0, 10);
  const todayVN = new Date(new Date(currentUtc).getTime() + 7 * 3600000).toISOString().slice(0, 10);
  assert.ok(expiryDay < todayVN, `Ngày hết hạn ${expiryDay} phải trước ngày Việt Nam ${todayVN}`);
}

test('Gói hết hạn theo ngày Việt Nam đúng cả trước 07:00 và tại biên ngày', () => {
  const expiry = '2026-11-24T00:00:00.000Z';
  for (const utc of ['2026-11-24T17:00:00Z', '2026-11-24T23:59:59Z', '2026-11-25T00:00:00Z', '2026-11-25T16:59:59Z'])
    assertExpiredOnVietnamDate(expiry, utc);
  // Trong chính ngày hết hạn, gói vẫn có thể dùng tới hết ngày Việt Nam.
  assert.throws(() => assertExpiredOnVietnamDate(expiry, '2026-11-24T16:59:59Z'));
  assert.throws(() => assertExpiredOnVietnamDate('2026-11-25', '2026-11-24T23:59:59Z'));
  assertExpiredOnVietnamDate('2026-12-31', '2026-12-31T17:00:00Z');
});

test('React check-in → HTTP → SQL: gói mới, Trọn gói hết hạn, PT và nhật ký trả chậm', {timeout:120000}, async()=>{
  const fixture=await createWebFixture();let vite,tree;
  const prior={fetch:globalThis.fetch,document:globalThis.document,cwd:process.cwd()};
  const previousEnv = Object.fromEntries(['VITE_AUTH_MODE', 'VITE_API_USE_MOCK'].map(k => [k, process.env[k]]));
  const evidence={...fixture.metadata,kind:'React TestRenderer + HTTP thật + SQL thật; không phải trình duyệt',cases:[]};
  try {
    process.env.VITE_AUTH_MODE = 'token';
    process.env.VITE_API_USE_MOCK = 'false';
    process.chdir(fileURLToPath(new URL('../../../frontend/',import.meta.url)));
    vite=await createServer({server:{middlewareMode:true,hmr:false},appType:'custom'});
    const {default:Page}=await vite.ssrLoadModule('/src/features/check-in/CheckInPage.jsx');
    const {AppProvider}=await vite.ssrLoadModule('/src/context/AppContext.jsx');
    let resolveOldLog;
    globalThis.document={body:{style:{}}};
    globalThis.fetch=async(url,options)=>{
      const response=await prior.fetch(fixture.baseUrl+url,options);
      if(new URL(url,'http://local').pathname==='/api/check-in/log'&&!resolveOldLog)
        return new Promise(resolve=>{resolveOldLog=()=>resolve(response);});
      return response;
    };
    const text=n=>typeof n==='string'?n:n?.children?.map(text).join('')||'';
    const button=label=>tree.root.findAllByType('button').find(n=>n.props['aria-label']===label||text(n)===label);
    const rows=()=>tree.root.findByType('tbody').findAllByType('tr').map(text);
    await act(async()=>{tree=TestRenderer.create(React.createElement(AppProvider,null,React.createElement(Page)));});
    await act(async()=>tree.root.findByProps({id:'api-token'}).props.onChange({target:{value:fixture.token}}));
    await act(async()=>tree.root.findByType('form').props.onSubmit({preventDefault(){}}));
    // Flush the real HTTP requests until gate selection is ready, bounded by 5 seconds.
    const deadline=Date.now()+5000;
    while(!resolveOldLog&&Date.now()<deadline)await act(async()=>new Promise(r=>setTimeout(r,20)));
    assert.ok(resolveOldLog);
    const scan=async qr=>{
      await act(async()=>tree.root.findByProps({placeholder:'Nhập hoặc quét mã QR'}).props.onChange({target:{value:qr}}));
      await act(async()=>button('Quét').props.onClick());
    };
    const before=await fixture.snapshot();assert.equal(before.logs.length,0);
    const expired=before.registrations.find(row=>row.MaHV===4);
    assert.equal(expired.TrangThai,'DangHoatDong');
    const [{ CurrentUtc }] = await fixture.query('SELECT SYSUTCDATETIME() AS CurrentUtc;');
    assertExpiredOnVietnamDate(expired.NgayHetHan, CurrentUtc);
    await scan('TASK8-A');const fresh=await fixture.snapshot();
    assert.equal(fresh.logs.length,1);assert.equal(fresh.logs[0].MaHV,1);assert.ok(rows()[0].includes(fresh.logs[0].MaCheckIn));
    assert.ok(text(tree.toJSON()).includes('ĐƯỢC PHÉP VÀO'));
    await act(async()=>resolveOldLog());assert.equal(rows().length,1);
    evidence.cases.push({name:'Gói vừa chuẩn bị hợp lệ + phản hồi nhật ký cũ',before,after:fresh,screen:text(tree.toJSON()),passed:true});
    await scan('TASK8-EXPIRED');const denied=await fixture.snapshot();
    assert.deepEqual(denied.logs,fresh.logs);assert.ok(text(tree.toJSON()).includes('TỪ CHỐI VÀO CỔNG'));
    assert.ok(text(tree.toJSON()).includes('Hội viên chưa có gói đủ điều kiện'));
    assert.equal(rows().length,1);
    evidence.cases.push({name:'Trọn gói hết hạn: đúng thông báo, không thêm log',before:fresh,after:denied,screen:text(tree.toJSON()),passed:true});
    await scan('TASK8-B');const pt=await fixture.snapshot();assert.equal(pt.logs.length,2);
    assert.equal(pt.registrations.find(r=>r.MaHV===2).SoBuoiConLai,10);
    assert.deepEqual(pt.registrations,denied.registrations);assert.equal(rows().length,2);
    evidence.cases.push({name:'PT hợp lệ: thêm đúng một log, giữ 10 buổi',before:denied,after:pt,screen:text(tree.toJSON()),passed:true});
    await act(async()=>button('Tải lại nhật ký').props.onClick());
    const reloadDeadline=Date.now()+5000;
    while(rows().length!==2&&Date.now()<reloadDeadline)await act(async()=>new Promise(r=>setTimeout(r,20)));
    assert.equal(rows().length,2);
    console.log(`PASS 3 ca React/HTTP/SQL; SQL ${fixture.metadata.version}; evidence .local/test-results/member-services/ket-qua-web-sql.json`);
  }finally{
    if(tree)await act(async()=>tree.unmount());await vite?.close();
    for (const [key, value] of Object.entries(previousEnv)) {
      if (value === undefined) delete process.env[key]; else process.env[key] = value;
    }
    globalThis.fetch=prior.fetch;globalThis.document=prior.document;process.chdir(prior.cwd);
    await fixture.close();console.log('Dropped isolated web test database: '+fixture.database);
    evidence.cleanup={databaseRemoved:true,completedAtUTC:new Date().toISOString()};
    evidence.passed=evidence.cases.length===3;
    const output = new URL('../../.local/test-results/member-services/', import.meta.url);
    await mkdir(output, { recursive: true });
    await writeFile(new URL('ket-qua-web-sql.json',output),JSON.stringify(evidence,null,2)+'\n');
  }
});
