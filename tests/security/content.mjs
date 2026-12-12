// ทดสอบความปลอดภัยของเนื้อหา/สื่อ — รันผ่าน run.mjs
import { chromium } from 'playwright-core';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { B, STATE, TOKENS, sql } from './helpers.mjs';
const { renderMarkdown } = await import(process.argv[2]);
const b64=o=>Buffer.from(JSON.stringify(o)).toString('base64url');
const d=b64({alg:'HS256',typ:'JWT'})+'.'+b64({sub:'a',email:'a@example.invalid',name:'Admin',role:'super_admin',exp:Math.floor(Date.now()/1000)+900});
const jwt=d+'.'+crypto.createHmac('sha256',TOKENS.jwt).update(d).digest('base64url');
let failures=0; const check=(n,ok,x='')=>{console.log(`${ok?'PASS':'FAIL'}  ${n}${x?'  '+x:''}`); if(!ok)failures++;};
const X=f=>`(window.__xss=window.__xss||[]).push('${f}')`;
const evil=f=>`ZZSEC <img src=x onerror="${X(f)}">`;
const browser=await chromium.launch({channel:'chrome'}); const ctx=await browser.newContext();
await ctx.addCookies([{name:'bs4u_session',value:jwt,url:B}]);
await ctx.route(u=>!/^(localhost|fonts\.(googleapis|gstatic)\.com)$/.test(new URL(u).hostname),r=>r.abort());
const p=await ctx.newPage(); const errors=[]; p.on('pageerror',e=>errors.push(e.message)); p.on('dialog',x=>x.accept());
const fired=async()=>{await p.waitForTimeout(350); return [...new Set(await p.evaluate(()=>window.__xss??[]))]};

// ---- 1) Markdown ----
const payloads=[
 `<script>${X('script')}</script>`, `<img src=x onerror="${X('img')}">`, `text <img src=x onerror="${X('inline-img')}"> text`,
 `<iframe src="javascript:parent.__xss=[1]"></iframe>`, `<svg onload="${X('svg')}"></svg>`, `<a href="javascript:${X('a')}">x</a>`,
 `<code>\n<img src=x onerror="${X('rawblock')}">`, `x <code><img src=x onerror="${X('rawblock2')}" //`, `<div onmouseover="x()">d</div>`, `<style>body{display:none}</style>`,
 `<form action="https://evil.example"><input name=password></form>`, `<meta http-equiv=refresh content="0;url=https://evil.example">`,
 `[a](javascript:alert(1))`, `[a](JaVaScRiPt:alert(1))`, `[a](javascript&#58;alert(1))`, `[a](javascript&colon;alert(1))`, `[a](&#106;avascript:alert(1))`, `[a](<java\tscript:alert(1)>)`, `[a](data:text/html;base64,PHNjcmlwdD4=)`, `[a](vbscript:x)`,
 `<javascript:alert(1)>`, `[a][r]\n\n[r]: javascript:alert(1)`, `![i](javascript:alert(1))`, `![i](data:image/svg+xml,<svg>)`,
 `[a](https://x.example/ "t\\" onmouseover=\\"${X('title')}")`, `![a" onerror="${X('alt')}](https://x.example/i.png)`, `![i](https://x.example/i.png 'q" onerror="${X('ititle')}')`,
 "```\"><img src=x onerror=1>\ncode\n```", `# <img src=x onerror="${X('heading')}">`, `| <img src=x onerror=1> |\n|---|\n| <b onclick=1>x</b> |`, `[![x](https://x.example/i.png)](javascript:alert(1))`,
];
const OK_TAGS=new Set('a,blockquote,br,code,del,em,h2,h3,h4,h5,h6,hr,img,input,li,ol,p,pre,strong,table,tbody,td,th,thead,tr,ul,div'.split(','));
await p.goto(B+'/nope-sec');
const bad=await p.evaluate(({list,ok})=>list.flatMap(([src,html])=>{const doc=new DOMParser().parseFromString(html,'text/html');const out=[];
  for(const el of [...doc.head.querySelectorAll('*'),...doc.body.querySelectorAll('*')]){const t=el.tagName.toLowerCase();
    if(!ok.includes(t))out.push(`<${t}> จาก ${src.slice(0,50)}`);
    if(t==='input'&&el.type!=='checkbox')out.push('input จาก '+src.slice(0,50));
    if(t==='div'&&el.className!=='table-scroll')out.push('div จาก '+src.slice(0,50));
    for(const a of el.attributes){if(/^on|^style$|^srcdoc$|^formaction$/i.test(a.name))out.push(`${a.name} จาก ${src.slice(0,50)}`);
      if(/^(href|src|action)$/i.test(a.name)){let s;try{s=new URL(a.value,'https://base.example/').protocol}catch{if(!/^https?:\/\//i.test(a.value))out.push('INVALID-URL '+JSON.stringify(a.value)+' จาก '+src.slice(0,60));continue}if(!['http:','https:','mailto:'].includes(s))out.push(`${s} จาก ${src.slice(0,50)}`)}}}
  return out}),{list:payloads.map(s=>[s,renderMarkdown(s)]),ok:[...OK_TAGS]});
check(`Markdown: ${payloads.length} รูปแบบโจมตี ได้เฉพาะแท็กและลิงก์ที่ปลอดภัย`,bad.length===0,bad.length+' จุด: '+[...new Set(bad)].slice(0,4).join(' | '));
const good=renderMarkdown('## หัวข้อ\n\n[ลิงก์](https://x.example/a?b=1&c=2 "ชื่อ") [ใน](/blog/) [สมอ](#a) [เมล](mailto:a@x.example) [rel](images/a.png)\n\n![รูป](https://asset.bs4u-tech.com/a.webp)\n\n```python\nif a < b and c > d: print("<ok>")\n```\n\n|ก|ข|\n|-|-|\n|1|`<b>`|');
check('Markdown: ลิงก์ รูป โค้ด ตาราง หัวข้อ ปกติยังใช้ได้',['href="https://x.example/a?b=1','href="/blog/"','href="#a"','href="mailto:a@x.example"','href="images/a.png"','src="https://asset.bs4u-tech.com/a.webp"','class="language-python"','&lt;ok&gt;','<table>','id="หัวข้อ"'].every(s=>good.includes(s))&&!good.includes('<b>'));

// ---- 2) เนื้อหาจาก AI agent → หน้า admin และหน้าสาธารณะ ----
const clean=()=>{for(const t of ['blog_posts','tools','foundation_articles','tutorials','lms_posts'])sql(`DELETE FROM ${t} WHERE slug LIKE 'zzsec%'`)}; clean();
try{
 const agent=(k,o)=>fetch(`${B}/api/agent/${k}/submit`,{method:'POST',headers:{Authorization:`Bearer ${TOKENS.agent}`,'Content-Type':'application/json'},body:JSON.stringify(o)});
 const faq=JSON.stringify([{q:`q</script><script>${X('jsonld')}</script>`,a:'a'}]), js=`javascript:${X('href')}`;
 const sent=[
  await agent('blog',{slug:'zzsec-blog',title:evil('blog.title'),body_md:`hello <img src=x onerror="${X('body')}">`,faq_json:faq}),
  await agent('tools',{subject_slug:'computer-vision',slug:'zzsec-tool',title:evil('tool.title'),body_md:'x',colab_url:js,faq_json:faq}),
  await agent('foundations',{subject_slug:'computer-vision',slug:'zzsec-found',title:evil('found.title'),body_md:'x',order_index:evil('found.order'),colab_url:js,github_url:js}),
  await agent('tutorials',{slug:'zzsec-tut',title:evil('tut.title'),device:evil('tut.device'),body_md:'x',order_index:evil('tut.order')}),
  await agent('blog',{slug:`zzsec-${evil('blog.slug')}`,title:'t',body_md:'x'})];
 console.log('      agent draft responses:',sent.map(r=>r.status).join(' '));
 await p.goto(B+'/admin/content/',{waitUntil:'networkidle'}); await p.waitForTimeout(800);
 let f=await fired(); check('admin content: ตารางจาก draft ของ agent รันโค้ดไม่ได้',f.length===0,f.join(','));
 const txt=await p.evaluate(()=>[...document.querySelectorAll('table td')].map(e=>e.textContent).join('\n'));
 check('admin content: แสดง title/device เป็นข้อความ',['tool.title','found.title','tut.title','tut.device'].every(k=>txt.includes(`push('${k}')`)));
 // บล็อกจาก agent → ร่างโพสต์ทีมงานใน /admin/posts (LMS ระยะ C)
 check('agent blog: slug ที่มี HTML ถูกปฏิเสธ (400)',sent[4].status===400);
 await p.goto(B+'/admin/posts/?filter=draft',{waitUntil:'networkidle'}); await p.waitForTimeout(800);
 f=await fired(); check('admin posts: ร่างจาก agent รันโค้ดไม่ได้',f.length===0,f.join(','));
 check('admin posts: แสดงหัวข้อร่างจาก agent เป็นข้อความ',(await p.evaluate(()=>document.querySelector('#list').textContent)).includes(`push('blog.title')`));
 // ปุ่มแก้ไขยังเติมฟอร์มถูกแถว
 await p.goto(B+'/admin/content/',{waitUntil:'networkidle'}); await p.click('button[data-tab=tutorials]'); const editable=await p.locator('#table-tutorials tr',{hasText:'tut.title'}).locator('[data-edit]').click({timeout:3000}).then(()=>true,()=>false);
 check('admin content: ปุ่มแก้ไขยังเติมฟอร์มถูกแถว',editable&&await p.inputValue('#form-tutorials [name=slug]')==='zzsec-tut');
 // วิชาที่ชื่อมี HTML ใน dropdown
 sql(`INSERT INTO subjects (slug,name_th,name_en,sort_order,status) VALUES ('zzsec-subj','</option></select><img src=x onerror="window.__xss=[String.fromCharCode(115)]">','x',99,'draft')`);
 await p.goto(B+'/admin/content/',{waitUntil:'networkidle'}); f=await fired(); check('admin content: ชื่อวิชาใน dropdown/ตารางรันโค้ดไม่ได้',f.length===0,f.join(','));
 sql(`DELETE FROM subjects WHERE slug='zzsec-subj'`);
 // เผยแพร่ (จำลอง admin กดโดยไม่ได้อ่านละเอียด)
 for(const t of ['tools','foundation_articles','tutorials'])sql(`UPDATE ${t} SET status='published' WHERE slug IN ('zzsec-tool','zzsec-found','zzsec-tut')`);
 sql(`UPDATE lms_posts SET status='published' WHERE slug='zzsec-blog'`);
 const teamId=JSON.parse(sql(`SELECT id FROM lms_posts WHERE slug='zzsec-blog'`))[0].results[0].id;
 const pub=[]; const hrefs=[];
 for(const u of [`/showcase/${teamId}/`,'/tools/computer-vision/zzsec-tool/','/foundations/computer-vision/zzsec-found/','/tutorials/zzsec-tut/','/showcase/?from=team','/tools/computer-vision/','/foundations/computer-vision/','/tutorials/']){
  const res=await p.goto(B+u,{waitUntil:'load'}); if(res.status()!==200)pub.push(u+' HTTP '+res.status()); (await fired()).forEach(x=>pub.push(`${u}:${x}`));
  hrefs.push(...(await p.$$eval('a[href]',a=>a.map(x=>x.protocol))).filter(s=>!['http:','https:','mailto:'].includes(s)).map(s=>u+' '+s));
  const ld=await p.$$eval('script[type="application/ld+json"]',s=>s.map(x=>{try{JSON.parse(x.textContent);return true}catch{return false}})); if(ld.includes(false))pub.push(u+' JSON-LD เสีย'); }
 check('หน้าสาธารณะ: เนื้อหาที่เผยแพร่รันโค้ดไม่ได้ และ JSON-LD ยังอ่านได้',pub.length===0,pub.slice(0,5).join(' | '));
 check('หน้าสาธารณะ: ไม่มีลิงก์ javascript:',hrefs.length===0,hrefs.slice(0,4).join(' | '));
 const api=await (await fetch(B+'/api/foundations/computer-vision/zzsec-found')).text();
 check('API สาธารณะ: ไม่ส่งลิงก์ javascript:',!api.includes('javascript:'));
}finally{clean(); sql(`DELETE FROM subjects WHERE slug='zzsec-subj'`);}

// ---- 3) Media ----
const item={key:'terra/x/a',url:`https://asset.bs4u-tech.com/x" onerror="${X('media.url')}`,filename:`a"><img src=x onerror="${X('media.filename')}">`,track:evil('media.track'),slug:evil('media.slug'),size:10,contentType:evil('media.type'),markdown:`![x](y)"><img src=x onerror="${X('media.md')}">`};
await p.route(/\/api\/admin\/media\?|\/api\/admin\/media$/,r=>r.request().method()==='GET'?r.fulfill({contentType:'application/json',body:JSON.stringify({items:[item],cursor:null})}):r.continue());
await p.goto(B+'/admin/media/',{waitUntil:'networkidle'}); await p.waitForSelector('#grid .card'); let f=await fired();
check('admin media: ข้อมูลไฟล์จาก R2 รันโค้ดไม่ได้',f.length===0,f.join(','));
check('admin media: แสดงชื่อไฟล์และ URL ตามจริง',(await p.textContent('#grid .filename'))===item.filename&&(await p.inputValue('#grid input[data-copy]'))===item.url);
await p.unroute(/\/api\/admin\/media\?|\/api\/admin\/media$/);
const up=async(name,type,body)=>{const fd=new FormData();fd.append('file',new File([body],name,{type}));fd.append('track','blog');fd.append('slug','zzsec');const r=await fetch(B+'/api/admin/media',{method:'POST',headers:{Cookie:`bs4u_session=${jwt}`,Origin:B},body:fd});return {status:r.status,j:await r.json().catch(()=>({}))}};
const svg=await up('a.svg','image/svg+xml','<svg xmlns="http://www.w3.org/2000/svg" onload="1"/>'); const spoof=await up('page.html','image/gif','<script>1</script>');
check('media upload: SVG/GIF ยังอัปโหลดได้ และนามสกุลไฟล์ตรงกับชนิดที่ตรวจ',svg.status===201&&svg.j.key.endsWith('.svg')&&spoof.status===201&&spoof.j.key.endsWith('.gif'),`${svg.j.key} ${spoof.j.key}`);
const dbs=execFileSync('find',[STATE+'/v3/r2','-name','*.sqlite','-not','-name','metadata.sqlite'],{encoding:'utf8'}).trim().split('\n');
const meta=dbs.map(f=>{try{return execFileSync('sqlite3',[f,`SELECT key||' '||http_metadata FROM _mf_objects WHERE key LIKE 'blog/zzsec/%'`],{encoding:'utf8'})}catch{return''}}).join('');
check('media upload: SVG ถูกตั้งให้ดาวน์โหลดเมื่อเปิดตรง (กันสคริปต์ใน SVG รัน)',/a\.svg .*attachment/.test(meta),meta.trim().split('\n').join(' ; ').slice(0,200));
for(const k of [svg.j.key,spoof.j.key].filter(Boolean)) await fetch(B+'/api/admin/media?key='+encodeURIComponent(k),{method:'DELETE',headers:{Cookie:`bs4u_session=${jwt}`,Origin:B}});
check('admin: ไม่มี JavaScript error',errors.length===0,errors.slice(0,3).join(' | '));
await browser.close();
console.log(failures?`\n${failures} FAILED`:'\nALL PASS'); process.exit(failures?1:0);
