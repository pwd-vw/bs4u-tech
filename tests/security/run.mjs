// ทดสอบความปลอดภัย (XSS / ลิงก์อันตราย / สื่อ) แบบครบวงจรในเครื่อง
// ใช้: npm run test:security    ต้องมี Google Chrome และ sqlite3
// ขั้นตอน: build → สร้าง D1/R2 ชั่วคราวจาก migrations → เปิด wrangler dev → รัน test → ปิดและลบข้อมูลชั่วคราว
// ไม่แตะข้อมูลใน .wrangler/state ของนักพัฒนา และไม่ต่อ production
import { spawn, execFileSync } from 'node:child_process';
import { build } from 'esbuild';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const dir = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(dir, '../..');
const port = process.env.PORT || '8797';
const base = `http://localhost:${port}`;
const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'www-sec-'));
const state = path.join(tmp, 'state');
const run = (cmd, args, opts = {}) => execFileSync(cmd, args, { cwd: repo, stdio: ['ignore', 'ignore', 'inherit'], ...opts });

let server;
let failed = false;
const stop = () => {
  // wrangler dev สร้าง process ลูก (workerd) — ปิดทั้งกลุ่ม
  if (server?.pid) try { process.kill(-server.pid, 'SIGTERM'); } catch {}
  fs.rmSync(tmp, { recursive: true, force: true });
};
process.on('SIGINT', () => { stop(); process.exit(130); });

try {
  if (await fetch(base).then(() => true, () => false)) throw new Error(`พอร์ต ${port} มีโปรแกรมอื่นใช้อยู่ — ตั้ง PORT=<พอร์ตอื่น>`);

  console.log('build…');
  run('npm', ['run', 'build']);

  console.log('สร้างฐานข้อมูลชั่วคราวจาก migrations…');
  for (const file of fs.readdirSync(path.join(repo, 'migrations')).filter((f) => f.endsWith('.sql')).sort()) {
    run('npx', ['wrangler', 'd1', 'execute', 'bs4u-tech-cms', '--local', '--persist-to', state, '--file', `migrations/${file}`]);
  }

  const envFile = path.join(tmp, 'test.vars');
  fs.writeFileSync(envFile, 'JWT_SECRET=local-test-jwt-secret\nSPOKE_SHARED_TOKEN=test-spoke-token\nCONTENT_AGENT_TOKEN=test-agent-token\n');
  server = spawn(
    'npx',
    ['wrangler', 'dev', '--local', '--config', 'dist/server/wrangler.json', '--persist-to', state, '--env-file', envFile, '--port', port, '--inspector-port', String(Number(port) + 1000)],
    { cwd: repo, detached: true, stdio: 'ignore' }
  );
  let ready = false;
  for (let i = 0; i < 90 && !ready; i++) {
    ready = await fetch(base).then((r) => r.ok, () => false);
    if (!ready) await new Promise((r) => setTimeout(r, 1000));
  }
  if (!ready) throw new Error('wrangler dev ไม่พร้อมภายใน 90 วินาที');

  // bundle ตัว render Markdown จริง เพื่อทดสอบตรง ๆ
  const renderer = path.join(tmp, 'content.mjs');
  await build({ entryPoints: [path.join(repo, 'src/lib/content.ts')], bundle: true, format: 'esm', platform: 'node', outfile: renderer, logLevel: 'error' });

  const env = { ...process.env, SEC_BASE_URL: base, SEC_STATE_DIR: state };
  for (const [name, args] of [['content & media', ['content.mjs', pathToFileURL(renderer).href]], ['stories', ['stories.mjs']]]) {
    console.log(`\n===== ${name}`);
    const code = await new Promise((resolve) => {
      spawn(process.execPath, [path.join(dir, args[0]), ...args.slice(1)], { cwd: repo, env, stdio: 'inherit' }).on('exit', resolve);
    });
    if (code !== 0) failed = true;
  }
} catch (error) {
  console.error(error.message);
  failed = true;
} finally {
  stop();
}
console.log(failed ? '\nSECURITY TESTS FAILED' : '\nSECURITY TESTS PASSED');
process.exit(failed ? 1 : 0);
