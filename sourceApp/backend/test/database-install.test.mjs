import assert from 'node:assert/strict';
import { test } from 'node:test';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';

test('Submission SQL installs on a new database, verifies business samples and cleans its own jobs/database', { timeout: 180000 }, async () => {
  const script = fileURLToPath(new URL('../../../Scripts/kiem-tra-cai-dat.ps1', import.meta.url));
  const { stdout } = await promisify(execFile)('powershell.exe', [
    '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', script,
    '-ServerInstance', process.env.MSSQL_SERVER || '.\\MSSQL2022',
  ], { windowsHide: true, timeout: 170000, maxBuffer: 8 * 1024 * 1024 });
  assert.match(stdout, /PASS installation on a new database/);
  assert.match(stdout, /CLEANED FitLife_InstallTest_[a-f0-9]{32}/);
  console.log('PASS SQL 01-07, CN18 Spa procedures, permissions and owned cleanup');
});
