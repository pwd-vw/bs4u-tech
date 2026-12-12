// ค่าที่ test ใช้ร่วมกัน — ชี้ localhost และฐานข้อมูลชั่วคราวเท่านั้น (run.mjs เป็นผู้กำหนด)
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const REPO = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
export const B = process.env.SEC_BASE_URL;
export const STATE = process.env.SEC_STATE_DIR;
export const TOKENS = { jwt: 'local-test-jwt-secret', spoke: 'test-spoke-token', agent: 'test-agent-token' };
if (!B || !STATE) throw new Error('รันผ่าน npm run test:security (tests/security/run.mjs)');
if (new URL(B).hostname !== 'localhost') throw new Error('test ชุดนี้รันกับ localhost เท่านั้น');

export const sql = (command) =>
  execFileSync(
    'npx',
    ['wrangler', 'd1', 'execute', 'bs4u-tech-cms', '--local', '--persist-to', STATE, '--json', '--command', command],
    { cwd: REPO, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }
  );

// sql() ด้านบนบล็อก event loop ระหว่างรอ wrangler — การเชื่อมต่อ keep-alive ที่ค้างไว้อาจถูกเซิร์ฟเวอร์ทดสอบปิดไปแล้ว
// คำขอถัดไปจึงได้ ECONNRESET: ลองใหม่ 1 ครั้งด้วยการเชื่อมต่อใหม่ (เฉพาะชุดทดสอบ ไม่เกี่ยวกับพฤติกรรมของเว็บ)
const realFetch = globalThis.fetch;
globalThis.fetch = (input, init) =>
  realFetch(input, init).catch((err) => {
    if (err?.cause?.code === 'ECONNRESET' || err?.cause?.code === 'UND_ERR_SOCKET') return realFetch(input, init);
    throw err;
  });
