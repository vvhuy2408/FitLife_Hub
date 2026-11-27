import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto';
import { mkdir, open, readFile, rename, rm, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { promisify } from 'node:util';

const deriveKey = promisify(scrypt);
const hashPattern = /^scrypt\$([a-f0-9]{32})\$([a-f0-9]{128})$/;
const dummyHash = `scrypt$${'0'.repeat(32)}$${'0'.repeat(128)}`;

export function normalizeUsername(value) {
  return typeof value === 'string' ? value.trim().toLowerCase() : '';
}

export async function hashPassword(password) {
  const salt = randomBytes(16);
  const key = await deriveKey(password, salt, 64);
  return `scrypt$${salt.toString('hex')}$${key.toString('hex')}`;
}

export async function verifyPassword(password, hash = dummyHash) {
  const [, salt, expected] = hashPattern.exec(hash);
  const actual = await deriveKey(password, Buffer.from(salt, 'hex'), 64);
  return timingSafeEqual(actual, Buffer.from(expected, 'hex'));
}

export function validateAccounts(list) {
  if (!Array.isArray(list) || list.length > 100) throw new Error('Cần cấu hình tối đa 100 tài khoản đăng nhập.');
  const accounts = new Map();
  for (const account of list) {
    const username = normalizeUsername(account?.username);
    if (!/^[a-z0-9][a-z0-9._-]{2,63}$/.test(username) || accounts.has(username) ||
        !['HoiVien', 'NhanSu'].includes(account.kind) || !Number.isInteger(account.id) ||
        account.id < 1 || account.id > 2147483647 || !hashPattern.test(account.passwordHash)) {
      throw new Error('Cấu hình tài khoản đăng nhập sai hoặc trùng tên.');
    }
    accounts.set(username, { username, kind: account.kind, id: account.id, passwordHash: account.passwordHash });
  }
  return accounts;
}

export async function readAccounts(path) {
  return JSON.parse(await readFile(path, 'utf8'));
}

export async function updateAccounts(path, change) {
  await mkdir(dirname(path), { recursive: true });
  const lockPath = path + '.lock';
  const lock = await open(lockPath, 'wx', 0o600);
  const temporary = path + '.' + randomBytes(8).toString('hex') + '.tmp';
  try {
    let existing = [];
    try { existing = await readAccounts(path); }
    catch (error) { if (error.code !== 'ENOENT') throw error; }
    const accounts = validateAccounts(existing);
    const result = change(accounts);
    if (result === false) return false;
    const checked = validateAccounts([...accounts.values()]);
    await writeFile(temporary, JSON.stringify([...checked.values()], null, 2) + '\n', { flag: 'wx', mode: 0o600 });
    await rename(temporary, path);
    return result;
  } finally {
    await lock.close();
    await rm(lockPath, { force: true });
    await rm(temporary, { force: true });
  }
}

export function replacePassword(path, previous, updated) {
  return updateAccounts(path, stored => {
    const current = stored.get(previous.username);
    if (!current || current.passwordHash !== previous.passwordHash ||
        current.kind !== previous.kind || current.id !== previous.id) return false;
    stored.set(updated.username, updated);
    return true;
  });
}
