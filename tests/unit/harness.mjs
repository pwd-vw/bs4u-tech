// ตัวช่วยทดสอบหน่วยของ src/lib/courses.ts — ไม่แตะ D1 จริง/เครือข่าย
// - bundle courses.ts ด้วย esbuild โดยแทน `cloudflare:workers` ด้วย env จำลอง (globalThis.__TEST_ENV)
// - D1 จำลองด้วย node:sqlite (ในหน่วยความจำ) + ใช้ไฟล์ migration จริงสร้างตาราง
import { DatabaseSync } from 'node:sqlite';
import { readFileSync, readdirSync, mkdtempSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { build } from 'esbuild';

const REPO = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

export const loadCourses = () => loadModule('src/lib/courses.ts');
export async function loadModule(rel) {
  const out = path.join(mkdtempSync(path.join(tmpdir(), 'lms-unit-')), 'mod.mjs');
  await build({
    entryPoints: [path.join(REPO, rel)],
    bundle: true, format: 'esm', platform: 'node', outfile: out, logLevel: 'silent',
    plugins: [{
      name: 'stub-workers',
      setup(b) {
        b.onResolve({ filter: /^cloudflare:workers$/ }, () => ({ path: 'cf-workers', namespace: 'stub' }));
        b.onLoad({ filter: /.*/, namespace: 'stub' }, () => ({ contents: 'export const env = new Proxy({}, { get: (_, k) => globalThis.__TEST_ENV?.[k] });', loader: 'js' }));
      },
    }],
  });
  return import(pathToFileURL(out).href);
}

class Stmt {
  constructor(db, sql, params = []) { this.db = db; this.sql = sql; this.params = params; }
  bind(...p) { return new Stmt(this.db, this.sql, p); }
  async first() { return this.db.prepare(this.sql).get(...this.params) ?? null; }
  async all() { return { results: this.db.prepare(this.sql).all(...this.params) }; }
  async run() { const r = this.db.prepare(this.sql).run(...this.params); return { meta: { changes: Number(r.changes) } }; }
}

/** D1 จำลอง: prepare/bind/first/all/run/batch (batch = transaction เดียว) */
/** legacy: true = สร้างถึงก่อน migration 0029 และไม่ล้างข้อมูลตั้งต้น (ใช้ทดสอบการย้ายข้อมูล) */
export function newDb({ legacy = false } = {}) {
  const raw = new DatabaseSync(':memory:');
  raw.exec('PRAGMA foreign_keys = ON');
  const d1 = {
    raw,
    prepare: (sql) => new Stmt(raw, sql),
    async batch(stmts) {
      raw.exec('BEGIN');
      try {
        const out = [];
        for (const s of stmts) {
          if (/^\s*select/i.test(s.sql)) out.push({ results: raw.prepare(s.sql).all(...s.params) });
          else out.push({ meta: { changes: Number(raw.prepare(s.sql).run(...s.params).changes) } });
        }
        raw.exec('COMMIT');
        return out;
      } catch (e) { raw.exec('ROLLBACK'); throw e; }
    },
  };
  const dir = path.join(REPO, 'migrations');
  const read = (f) => readFileSync(path.join(dir, f), 'utf8');
  for (const f of ['0007_lms.sql', '0008_lms_grants.sql', '0010_lms_experiment_coins.sql', '0028_lms_check_draws.sql']) raw.exec(read(f));
  // 0014 มี INSERT…SELECT จากตารางอื่น — ใช้เฉพาะ ALTER TABLE ของ LMS
  for (const line of read('0014_lms_open_courses.sql').split('\n')) if (/^ALTER TABLE lms_/.test(line)) raw.exec(line.replace(/--.*$/, ''));
  d1.runMigration = (f) => raw.exec(read(f));
  if (legacy) return d1;
  raw.exec('DELETE FROM lms_missions; DELETE FROM lms_levels; DELETE FROM lms_courses; DELETE FROM lms_progress; DELETE FROM lms_rewards');
  raw.exec(read('0029_lms_check_questions.sql'));
  raw.exec(read('0030_lms_review_workflow.sql'));
  raw.exec(read('0031_lms_learner_meta.sql'));
  // ล้างข้อมูลตั้งต้นของ migration — แต่ละเทสต์สร้างข้อมูลเอง
  return d1;
}

let seq = 100;
/** สร้างหลักสูตรทดสอบ: levels = [{free, missions:[{xp,coins,check?}]}] */
export function seed(db, { kind = 'product', status = 'published', completion = { xp: 100, coins: 45 }, levels, products = [] }) {
  const cid = ++seq;
  const r = db.raw;
  r.prepare(`INSERT INTO lms_courses (id, slug, title, board, products_json, completion_coins, completion_xp, status, kind) VALUES (?,?,?,?,?,?,?,?,?)`)
    .run(cid, `c${cid}`, 'T', 'B', JSON.stringify(products), completion.coins, completion.xp, status, kind);
  const missionIds = [];
  levels.forEach((lv, i) => {
    const lid = ++seq;
    r.prepare(`INSERT INTO lms_levels (id, course_id, order_index, title, is_free) VALUES (?,?,?,?,?)`).run(lid, cid, i + 1, `L${i + 1}`, lv.free ? 1 : 0);
    lv.missions.forEach((m, j) => {
      const mid = ++seq;
      const check = m.check ?? { type: 'choice', question: `q${mid}`, options: ['a', 'b', 'c'], answer: 1 };
      const isRead = check.type === 'read';
      r.prepare(`INSERT INTO lms_missions (id, course_id, level_id, order_index, slug, title, body_md, check_json, check_mode, xp, coins, status) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)`)
        .run(mid, cid, lid, j + 1, `m${mid}`, `M${mid}`, 'x', JSON.stringify(isRead ? check : { type: 'questions' }), isRead ? 'read' : 'questions', m.xp ?? 10, m.coins ?? 10, m.status ?? 'published');
      if (!isRead) {
        const qs = check.type === 'pool' ? check.questions : [check];
        qs.forEach((q, k) => {
          const { type, question, is_active: _a, ...spec } = q;
          r.prepare(`INSERT INTO lms_check_questions (id, mission_id, position, type, question, spec_json, is_active) VALUES (?,?,?,?,?,?,?)`)
            .run(`q${mid}-${k}`, mid, k, type, question, JSON.stringify(spec), q.is_active === 0 ? 0 : 1);
        });
      }
      missionIds.push(mid);
    });
  });
  return { courseId: cid, missionIds };
}

export const user = (id = 'u1', email = 'u1@example.invalid', extra = {}) => ({ id, email, name: id, role: 'user', admin_scopes: [], ...extra });
