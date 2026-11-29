import assert from 'node:assert/strict';
import { test } from 'node:test';
import React from 'react';
import TestRenderer, { act } from 'react-test-renderer';
import { createServer } from 'vite';

test('Trang Hội viên giữ tab PT thật độc lập với phiên Huy và tài khoản demo của khung', async () => {
  const prior = { fetch:globalThis.fetch, document:globalThis.document, storage:globalThis.sessionStorage,
    env:process.env.VITE_PT_USE_MOCK, authMode:process.env.VITE_AUTH_MODE };
  process.env.VITE_AUTH_MODE='token';
  process.env.VITE_PT_USE_MOCK='false';
  globalThis.document={body:{style:{}}};
  globalThis.sessionStorage={getItem:key=>key==='fitlife.pt.token'?'pt-member-token':null};
  const paths=[];
  globalThis.fetch=async (url,options)=>{
    const path=new URL(url,'http://local').pathname; paths.push(path);
    assert.equal(options.headers.Authorization,'Bearer pt-member-token');
    if(path==='/api/pt/session') return Response.json({data:{role:'HoiVien',maHV:11}});
    if(path==='/api/pt/dang-ky') return Response.json({data:[{MaDK:5,TenGoi:'PT từ backend chung',SoBuoiConLai:12,MaCN:1}]});
    if(path==='/api/pt/lich-hen') return Response.json({data:[]});
    throw new Error('Unexpected API: '+path);
  };
  const vite=await createServer({server:{middlewareMode:true,hmr:false},appType:'custom'});
  let tree;
  try {
    const {default:Page}=await vite.ssrLoadModule('/src/features/hoi-vien/HoiVienPage.jsx');
    const {AppProvider}=await vite.ssrLoadModule('/src/context/AppContext.jsx');
    await act(async()=>{tree=TestRenderer.create(React.createElement(AppProvider,null,React.createElement(Page)));});
    assert.ok(paths.includes('/api/pt/session'));
    assert.ok(paths.includes('/api/pt/dang-ky'));
    assert.ok(JSON.stringify(tree.toJSON()).includes('PT từ backend chung'));
    assert.ok(!paths.some(path=>path.startsWith('/api/huy/')||path.startsWith('/api/hoi-vien/')));
  } finally {
    if(tree) await act(async()=>tree.unmount());
    await vite.close();
    globalThis.fetch=prior.fetch;globalThis.document=prior.document;globalThis.sessionStorage=prior.storage;
    if(prior.env===undefined) delete process.env.VITE_PT_USE_MOCK;else process.env.VITE_PT_USE_MOCK=prior.env;
    if(prior.authMode===undefined) delete process.env.VITE_AUTH_MODE;else process.env.VITE_AUTH_MODE=prior.authMode;
  }
});
