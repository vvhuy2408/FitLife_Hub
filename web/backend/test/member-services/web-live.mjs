// Máy chủ thử thủ công bằng trình duyệt; JSON stdin chỉ đọc snapshot hoặc đóng fixture.
import {createInterface} from 'node:readline';
import {fileURLToPath} from 'node:url';
import {mkdir,writeFile} from 'node:fs/promises';
import {resolve} from 'node:path';
import {createServer} from '../../../frontend/node_modules/vite/dist/node/index.js';
import {createWebFixture} from './web-fixture.mjs';
if(!process.stdin.isTTY)throw new Error('Cần terminal tương tác để đóng fixture bằng lệnh JSON; không chạy qua pipe.');
const cwd=process.cwd(),fixture=await createWebFixture();let vite,input;
const stop=()=>{input?.close();process.stdin.pause();};
process.once('SIGINT',stop);process.once('SIGTERM',stop);
const output=resolve('.local/browser-evidence.json');
const evidence={...fixture.metadata,kind:'Kiểm tra thủ công qua trình duyệt Windows; snapshot SQL do runner đọc',stages:[]};
try {
  const local=resolve('.local');await mkdir(local,{recursive:true});
  await writeFile(resolve(local,'web-test-token.txt'),fixture.token+'\n',{mode:0o600});
  process.chdir(fileURLToPath(new URL('../../../frontend/',import.meta.url)));
  process.env.API_PROXY_TARGET=fixture.baseUrl;
  process.env.VITE_AUTH_MODE='token';
  vite=await createServer({server:{host:'127.0.0.1',port:5176,strictPort:true,hmr:false}});await vite.listen();
  process.chdir(cwd);
  await writeFile(resolve(local,'web-test-run.json'),JSON.stringify({url:'http://127.0.0.1:5176',database:fixture.database,tokenFile:resolve(local,'web-test-token.txt')},null,2));
  console.log('READY http://127.0.0.1:5176; token file .local/web-test-token.txt; QR: TASK8-A (new), TASK8-EXPIRED, TASK8-B (PT).');
  input=createInterface({input:process.stdin});
  for await (const line of input) {
    const command=JSON.parse(line);
    if(command.action==='close')break;
    if(command.action!=='snapshot')throw new Error('Unsupported command');
    const stage={label:command.label,checkedAtUTC:new Date().toISOString(),...await fixture.snapshot()};
    evidence.stages.push(stage);await writeFile(output,JSON.stringify(evidence,null,2)+'\n');console.log(JSON.stringify(stage));
  }
} finally {
  input?.close();process.stdin.pause();process.off('SIGINT',stop);process.off('SIGTERM',stop);
  await vite?.close();process.chdir(cwd);await fixture.close();
  evidence.status=evidence.stages.length?'snapshots_recorded':'no_browser_steps_verified';
  evidence.cleanedUpAtUTC=new Date().toISOString();await writeFile(output,JSON.stringify(evidence,null,2)+'\n');
  console.log('Closed isolated web fixture: '+fixture.database);
}
