// Stories ย้ายเป็นโพสต์ "จากทีมงาน" (LMS ระยะ C) — ช่องรับจาก Spoke ปิดแล้ว · รันผ่าน run.mjs
import crypto from 'node:crypto';
import { B, TOKENS, sql } from './helpers.mjs';
const rows=(c)=>JSON.parse(sql(c))[0].results;
let failures=0; const check=(n,ok,x='')=>{console.log(`${ok?'PASS':'FAIL'}  ${n}${x?'  '+x:''}`); if(!ok)failures++;};
const b64=o=>Buffer.from(JSON.stringify(o)).toString('base64url');
const d=b64({alg:'HS256',typ:'JWT'})+'.'+b64({sub:'a',email:'a@example.invalid',name:'Admin',role:'super_admin',exp:Math.floor(Date.now()/1000)+900});
const jwt=d+'.'+crypto.createHmac('sha256',TOKENS.jwt).update(d).digest('base64url');
const submit=(tok)=>fetch(B+'/api/stories/submit',{method:'POST',headers:{Authorization:`Bearer ${tok}`,'Content-Type':'application/json'},body:JSON.stringify({project_slug:'terra',title:'x',summary:'s',source_url:'https://terra.bs4u-tech.com/x'})});
check('Spoke submit: ปิดแล้ว (410)',(await submit(TOKENS.spoke)).status===410);
check('Spoke submit: ไม่ว่า token ไหนก็ไม่รับ (410)',(await submit('wrong')).status===410);
let r=await fetch(B+'/stories/',{redirect:'manual'});
check('/stories/ → 301 /showcase/?from=team',r.status===301&&r.headers.get('location')?.endsWith('/showcase/?from=team'),`${r.status} ${r.headers.get('location')}`);
r=await fetch(B+'/admin/stories/',{redirect:'manual',headers:{Cookie:`bs4u_session=${jwt}`}});
check('/admin/stories/ → /admin/posts/',[301,302].includes(r.status)&&r.headers.get('location')?.includes('/admin/posts/'));
const migrated=rows(`SELECT COUNT(*) n FROM lms_posts WHERE legacy_ref LIKE 'story:%' AND is_team = 1`)[0].n;
const src=rows(`SELECT COUNT(*) n FROM stories WHERE status IN ('published','pending')`)[0].n;
check('Stories เดิมย้ายเป็นโพสต์ทีมงานครบ',migrated===src,`${migrated}/${src}`);
const blogs=rows(`SELECT COUNT(*) n FROM blog_posts`)[0].n, moved=rows(`SELECT COUNT(*) n FROM lms_posts WHERE legacy_ref LIKE 'blog:%'`)[0].n;
check('บล็อกเดิมย้ายเป็นโพสต์ทีมงานครบ (รวมร่าง)',blogs>0&&moved===blogs,`${moved}/${blogs}`);
const one=rows(`SELECT b.slug, p.id, p.status FROM blog_posts b JOIN lms_posts p ON p.legacy_ref = 'blog:' || b.id WHERE b.status = 'published' LIMIT 1`)[0];
if(one){
  r=await fetch(`${B}/blog/${one.slug}/`,{redirect:'manual'});
  check('/blog/<slug>/ เดิม → 301 /showcase/<id>/',r.status===301&&r.headers.get('location')?.endsWith(`/showcase/${one.id}/`),`${r.status} ${r.headers.get('location')}`);
  const html=await (await fetch(`${B}/showcase/${one.id}/`)).text();
  check('โพสต์ทีมงาน: แสดงเป็น "จากทีมงาน" ไม่มีปุ่มรายงาน',html.includes('บันทึกหน้างาน')&&!html.includes('class="report"'));
}
r=await fetch(B+'/blog/',{redirect:'manual'});
check('/blog/ → 301 /showcase/?from=team',r.status===301);
const draft=rows(`SELECT id FROM lms_posts WHERE is_team = 1 AND status = 'draft' LIMIT 1`)[0];
if(draft){
  check('ร่างทีมงาน: คนทั่วไป 404 · แอดมินเห็น',(await fetch(`${B}/showcase/${draft.id}/`)).status===404&&(await (await fetch(`${B}/showcase/${draft.id}/`,{headers:{Cookie:`bs4u_session=${jwt}`}})).text()).includes('ร่าง — ยังไม่เผยแพร่'));
  const ap=(body)=>fetch(B+'/api/admin/posts',{method:'POST',headers:{Cookie:`bs4u_session=${jwt}`,Origin:B,'Content-Type':'application/json'},body:JSON.stringify(body)});
  check('แอดมินเผยแพร่ร่าง → คนทั่วไปเห็น',(await ap({id:draft.id,action:'publish'})).status===200&&(await fetch(`${B}/showcase/${draft.id}/`)).status===200);
  check('แอดมินแก้ไขโพสต์ทีมงาน (หัวข้อ + ผูกหลักสูตร)',(await ap({id:draft.id,action:'update',title:'แก้หัวข้อแล้ว',body_md:'# x',course_id:1})).status===200&&rows(`SELECT title, course_id FROM lms_posts WHERE id = ${draft.id}`)[0].course_id===1);
  check('แอดมินแก้ไขโพสต์ผู้เรียนไม่ได้',(await ap({id:-1,action:'update',title:'x',body_md:'x'})).status===404);
}
check('agent blog: slug ซ้ำ → 409',await (async()=>{const s=rows(`SELECT slug FROM lms_posts WHERE slug IS NOT NULL LIMIT 1`)[0]?.slug; if(!s) return true; const x=await fetch(B+'/api/agent/blog/submit',{method:'POST',headers:{Authorization:`Bearer ${TOKENS.agent}`,'Content-Type':'application/json'},body:JSON.stringify({slug:s,title:'t',body_md:'x'})}); return x.status===409;})());
console.log(failures?`\n${failures} FAILED`:'\nALL PASS');
process.exit(failures?1:0);
