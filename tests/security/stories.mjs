// ทดสอบความปลอดภัยของ story (API รับเข้า → หน้า admin → หน้าสาธารณะ) — รันผ่าน run.mjs
import { chromium } from 'playwright-core';
import crypto from 'node:crypto';
import { B, TOKENS, sql } from './helpers.mjs';
const MARK='SECTEST';
const rows=(c)=>JSON.parse(sql(c))[0].results;
const b64=o=>Buffer.from(JSON.stringify(o)).toString('base64url');
const d=b64({alg:'HS256',typ:'JWT'})+'.'+b64({sub:'a',email:'a@example.invalid',name:'Admin',role:'super_admin',exp:Math.floor(Date.now()/1000)+900});
const jwt=d+'.'+crypto.createHmac('sha256',TOKENS.jwt).update(d).digest('base64url');
const admin={Cookie:`bs4u_session=${jwt}`,Origin:B,'Content-Type':'application/json'};
let failures=0; const check=(n,ok,x='')=>{console.log(`${ok?'PASS':'FAIL'}  ${n}${x?'  '+x:''}`); if(!ok)failures++;};
const evil=f=>`${MARK} <img src=x onerror="(window.__xss=window.__xss||[]).push('${f}')">`;
const submit=(o)=>fetch(B+'/api/stories/submit',{method:'POST',headers:{Authorization:`Bearer ${TOKENS.spoke}`,'Content-Type':'application/json'},body:typeof o==='string'?o:JSON.stringify(o)});
const base={project_slug:'terra',title:`${MARK} ok`,summary:'s',source_url:'https://terra.bs4u-tech.com/blog/x'};
const cleanup=()=>sql(`DELETE FROM stories WHERE title LIKE '${MARK}%'`);
cleanup();
try {
  // 1) API รับเข้า
  const bad={ 'javascript:':'javascript:alert(1)', 'JavaScript: ตัวใหญ่/เว้นวรรคนำหน้า':'  JavaScript:alert(1)', 'java\\tscript:':'java\tscript:alert(1)', 'data:':'data:text/html,<script>alert(1)</script>', 'vbscript:':'vbscript:x', 'http (ไม่เข้ารหัส)':'http://terra.bs4u-tech.com/x', 'relative':'/stories/x', 'protocol-relative':'//evil.example/x', 'มี user:pass':'https://a:b@evil.example/', 'ไม่ใช่ string':{a:1} };
  const accepted=[]; for(const [n,u] of Object.entries(bad)){ const r=await submit({...base,title:`${MARK} url`,source_url:u}); if(r.status!==400) accepted.push(`${n}=${r.status}`); }
  check('submit: ปฏิเสธ source_url ที่ไม่ใช่ https',accepted.length===0,accepted.join(', '));
  const types=[]; for(const [n,o] of Object.entries({'body เป็น null':'null','title เป็น object':{...base,title:{a:1}},'summary เป็น array':{...base,summary:['x']},'metrics เป็น string':{...base,metrics:'x'}})){ const r=await submit(o); if(r.status!==400) types.push(`${n}=${r.status}`); }
  check('submit: ปฏิเสธชนิดข้อมูลผิด',types.length===0,types.join(', '));
  cleanup();
  const okRes=await submit({...base,title:evil('title'),summary:evil('summary'),metrics:{[evil('metric-key')]:evil('metric-value')},source_url:'https://terra.bs4u-tech.com/x?q="><img src=x onerror=(window.__xss=window.__xss||[]).push(1)>'});
  check('submit: story ปกติแบบ https ยังรับได้',okRes.status===201,String(okRes.status));
  // 2) แถวอันตรายที่อาจค้างในฐานข้อมูลจากก่อนแก้
  sql(`INSERT INTO stories (project_id,title,summary,source_url,is_featured,submitted_at,status) VALUES (1,'${MARK} legacy pending','s','javascript:window.__xss=[1]',0,datetime('now'),'pending'),(1,'${MARK} legacy published','s','javascript:window.__xss=[1]',0,datetime('now'),'published')`);
  const browser=await chromium.launch({channel:'chrome'}); const ctx=await browser.newContext();
  await ctx.addCookies([{name:'bs4u_session',value:jwt,url:B}]); await ctx.route(u=>!/^(localhost|fonts\.(googleapis|gstatic)\.com)$/.test(new URL(u).hostname),r=>r.abort());
  const p=await ctx.newPage(); const errors=[]; p.on('pageerror',e=>errors.push(e.message)); const dialogs=[]; p.on('dialog',x=>{dialogs.push(x.message());x.accept();});
  await p.goto(B+'/admin/stories/',{waitUntil:'networkidle'}); await p.waitForTimeout(500);
  const fired=await p.evaluate(()=>window.__xss??[]);
  check('admin: ข้อความใน story รันโค้ดไม่ได้',fired.length===0,[...new Set(fired)].join(','));
  const text=await p.textContent('#pending-list');
  check('admin: แสดง title / summary / metrics เป็นข้อความ',['title','summary','metric-key','metric-value'].every(f=>text.includes(`push('${f}')`)));
  const links=await p.$$eval('#admin-main a[href]',a=>a.map(x=>x.getAttribute('href')));
  check('admin: ไม่มีลิงก์ที่ไม่ใช่ https/path ภายใน',links.every(h=>h.startsWith('https://')||h.startsWith('/')),links.filter(h=>!/^(https:|\/)/.test(h)).join(','));
  const legacy=p.locator('#pending-list .story-card',{hasText:'legacy pending'});
  check('admin: story ที่ลิงก์อันตราย ปุ่มอนุมัติถูกปิด แต่ปฏิเสธได้',await legacy.locator('[data-action=approve]').isDisabled()&&await legacy.locator('[data-action=reject]').isEnabled());
  const legacyId=rows(`SELECT id FROM stories WHERE title='${MARK} legacy pending'`)[0].id;
  const ap=await fetch(B+'/api/admin/stories',{method:'POST',headers:admin,body:JSON.stringify({id:legacyId,action:'approve'})});
  check('admin API: อนุมัติลิงก์อันตรายไม่ได้ (บังคับฝั่ง server)',ap.status===400&&rows(`SELECT status FROM stories WHERE id=${legacyId}`)[0].status==='pending',String(ap.status));
  // อนุมัติ story ปกติผ่านปุ่มจริง
  const good=p.locator('#pending-list .story-card',{hasText:"push('title')"});
  if(await good.count()){ await good.locator('[data-action=approve]').click(); await p.waitForTimeout(1000); }
  check('admin: ปุ่มอนุมัติ story ปกติยังทำงาน',rows(`SELECT count(*) n FROM stories WHERE title LIKE '${MARK}%img%' AND status='published'`)[0].n===1);
  const rej=p.locator('#pending-list .story-card',{hasText:'legacy pending'}); if(await rej.count()){ await rej.locator('[data-action=reject]').click(); await p.waitForTimeout(800); }
  check('admin: ปุ่มปฏิเสธยังทำงาน',rows(`SELECT status FROM stories WHERE id=${legacyId}`)[0].status==='rejected');
  check('admin: ตารางทั้งหมดไม่รันโค้ด',(await p.evaluate(()=>window.__xss??[])).length===0);
  check('admin: ไม่มี JavaScript error',errors.length===0,errors.join(' | '));
  // 3) หน้าสาธารณะและ API
  await p.goto(B+'/stories/',{waitUntil:'networkidle'});
  const pub=await p.$$eval('main a[href]',a=>a.map(x=>x.getAttribute('href')));
  check('/stories: ไม่มีลิงก์ javascript:',!pub.some(h=>/^\s*javascript:/i.test(h)));
  check('/stories: ไม่รันโค้ด และยังมีลิงก์ของ story ปกติ',(await p.evaluate(()=>window.__xss??[])).length===0&&pub.some(h=>h.startsWith('https://terra.bs4u-tech.com/x')));
  const api=await (await fetch(B+'/api/stories')).json();
  check('/api/stories: ไม่ส่งลิงก์อันตรายออกไป',!JSON.stringify(api.stories.map(s=>s.source_url)).toLowerCase().includes('javascript:'));
  await browser.close();
} finally { cleanup(); }
console.log(failures?`\n${failures} FAILED`:'\nALL PASS'); process.exit(failures?1:0);
