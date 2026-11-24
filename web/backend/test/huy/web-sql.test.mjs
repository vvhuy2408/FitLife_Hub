import assert from 'node:assert/strict';
import { test } from 'node:test';
import { writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { createServer } from '../../../frontend/node_modules/vite/dist/node/index.js';
import React from '../../../frontend/node_modules/react/index.js';
import TestRenderer,{ act } from '../../../frontend/node_modules/react-test-renderer/index.js';
import {createWebFixture} from './web-fixture.mjs';

test('React check-in → HTTP → SQL: gói mới, Trọn gói hết hạn, PT và nhật ký trả chậm', {timeout:120000}, async()=>{
  const fixture=await createWebFixture();let vite,tree;
  const prior={fetch:globalThis.fetch,document:globalThis.document,cwd:process.cwd()};
  const evidence={...fixture.metadata,kind:'React TestRenderer + HTTP thật + SQL thật; không phải trình duyệt',cases:[]};
  try {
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
    const button=label=>tree.root.findAllByType('button').find(n=>text(n)===label);
    const rows=()=>tree.root.findByType('tbody').findAllByType('tr').map(text);
    await act(async()=>{tree=TestRenderer.create(React.createElement(AppProvider,null,React.createElement(Page)));});
    await act(async()=>tree.root.findByProps({id:'huy-token'}).props.onChange({target:{value:fixture.token}}));
    await act(async()=>tree.root.findByType('form').props.onSubmit({preventDefault(){}}));
    // Flush the real HTTP requests until gate selection is ready, bounded by 5 seconds.
    const deadline=Date.now()+5000;
    while(!resolveOldLog&&Date.now()<deadline)await act(async()=>new Promise(r=>setTimeout(r,20)));
    assert.ok(resolveOldLog);
    const scan=async qr=>{
      await act(async()=>tree.root.findByProps({placeholder:'T5-HUY-TRON_HET_HAN'}).props.onChange({target:{value:qr}}));
      await act(async()=>button('Quét').props.onClick());
    };
    const before=await fixture.snapshot();assert.equal(before.logs.length,0);
    const expired=before.registrations.find(row=>row.MaHV===4);
    assert.equal(expired.TrangThai,'DangHoatDong');
    assert.ok(new Date(expired.NgayHetHan).getTime()<Date.now()-24*3600000);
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
    console.log(`PASS 3 ca React/HTTP/SQL; SQL ${fixture.metadata.version}; evidence ket-qua-web-sql.json`);
  }finally{
    if(tree)await act(async()=>tree.unmount());await vite?.close();
    globalThis.fetch=prior.fetch;globalThis.document=prior.document;process.chdir(prior.cwd);
    await fixture.close();console.log('Dropped isolated web test database: '+fixture.database);
    evidence.cleanup={databaseRemoved:true,completedAtUTC:new Date().toISOString()};
    evidence.passed=evidence.cases.length===3;
    await writeFile(new URL('./ket-qua-web-sql.json',import.meta.url),JSON.stringify(evidence,null,2)+'\n');
  }
});
