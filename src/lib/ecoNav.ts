/**
 * Nav bar กลางของระบบนิเวศ — pwdvisionworks.com / catalog, www, auth
 *
 * ต้นฉบับ: www_bs4u_tech_com/src/lib/ecoNav.ts
 * สำเนา:   piwd-os/src/shared/ecoNav.ts, bs4u-auth/src/ecoNav.ts
 * แก้ที่ต้นฉบับเท่านั้น แล้วคัดลอกไปทับสำเนา ตรวจด้วย scripts/check-eco-nav.sh
 *
 * ไม่มี import ใด ๆ และคืนค่าเป็น string เพื่อใช้ได้ทั้ง Astro, Hono JSX และ Worker ธรรมดา
 * วิธีใส่ในหน้า: ECO_NAV_CSS ใน <style>, renderEcoNav() เป็น element แรกใน <body>
 * (ต้องเป็นลูกตรงของ body ที่ไม่มีกรอบอื่นครอบ ไม่เช่นนั้น sticky จะไม่ทำงาน), ECO_NAV_JS ใน <script> ต่อจาก nav
 * ห้ามใช้เครื่องหมายคำพูดใน CSS — บาง renderer escape ข้อความใน <style>
 */

export type EcoSite = 'shop' | 'www' | 'auth';

export const ECO_SHOP_URL = 'https://pwdvisionworks.com/';
export const ECO_WWW_URL = 'https://www.bs4u-tech.com/';
export const ECO_PROFILE_URL = 'https://auth.bs4u-tech.com/profile';

const SITES: { site: EcoSite; label: string; href: string }[] = [
  { site: 'shop', label: 'ร้านค้า', href: ECO_SHOP_URL },
  { site: 'www', label: 'แล็บเมกเกอร์', href: ECO_WWW_URL },
];

// โปรเจกต์ใน subdomain (TERRA, IRIS, GROW, FTIA, SynthLab) ยังไม่พร้อมเปิด — ซ่อนเมนู "โปรเจกต์" ไว้ก่อน (เจ้าของสั่ง 12 ธ.ค. 2569)
// เปิดกลับ: ใส่รายการเดิมกลับเข้า array นี้
//   { label: 'TERRA', href: 'https://terra.bs4u-tech.com/' },
//   { label: 'IRIS', href: 'https://iris.bs4u-tech.com/' },
//   { label: 'GROW', href: 'https://grow.bs4u-tech.com/' },
//   { label: 'FTIA', href: 'https://ftia.bs4u-tech.com/' },
//   { label: 'SynthLab', href: 'https://synthlab.bs4u-tech.com/' },
const PROJECTS: { label: string; href: string }[] = [];

export interface EcoLink {
  href: string;
  label: string;
  current?: boolean;
}

export interface EcoUser {
  email: string;
  name?: string | null;
  role?: string | null;
  avatarUrl?: string | null;
}

export type EcoLogout =
  /** ส่งฟอร์ม POST ไปที่ route ของเว็บเอง */
  | { kind: 'form'; action: string }
  /** เรียก POST <url> แบบส่ง cookie แล้วไปหน้า after (จัดการโดย ECO_NAV_JS) */
  | { kind: 'fetch'; url: string; after: string };

export interface EcoAccount {
  user: EcoUser | null;
  loginHref: string;
  /** รายการในเมนูผู้ใช้ เช่น โปรไฟล์ คำสั่งซื้อ Admin — แต่ละเว็บกำหนดตามสิทธิ์ */
  menu?: EcoLink[];
  logout?: EcoLogout;
}

export interface EcoNavOptions {
  site: EcoSite;
  brand: { href: string; label: string };
  links: EcoLink[];
  /** ปุ่มหลักที่เห็นตลอดแม้บนมือถือ (ตอนนี้ใช้กับตะกร้าสินค้า) */
  cart?: { href: string; label: string; count?: number; current?: boolean };
  account?: EcoAccount;
}

const ESCAPES: Record<string, string> = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
const esc = (value: unknown) => String(value ?? '').replace(/[&<>"']/g, (c) => ESCAPES[c]);
const current = (on?: boolean) => (on ? ' aria-current="page"' : '');

const CART_ICON =
  '<svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="9" cy="20" r="1.4"/><circle cx="18" cy="20" r="1.4"/><path d="M2.5 3.5h3l2.4 11.2a1.5 1.5 0 0 0 1.5 1.2h8.4a1.5 1.5 0 0 0 1.5-1.1l1.7-6.8H6.4"/></svg>';

export function renderEcoAccount({ user, loginHref, menu = [], logout }: EcoAccount): string {
  if (!user) return `<a class="eco-login" href="${esc(loginHref)}">เข้าสู่ระบบ</a>`;

  const label = user.name || user.email;
  const role = /^[a-z_]+$/.test(user.role ?? '') ? (user.role as string) : '';
  const initial = esc(([...label][0] ?? 'U').toUpperCase());
  const avatar =
    user.avatarUrl && /^https:\/\//.test(user.avatarUrl)
      ? `<img class="eco-avatar" src="${esc(user.avatarUrl)}" alt="" referrerpolicy="no-referrer">`
      : `<span class="eco-avatar" aria-hidden="true">${initial}</span>`;
  const logoutHtml = !logout
    ? ''
    : logout.kind === 'form'
      ? `<form method="post" action="${esc(logout.action)}"><button type="submit" class="eco-item eco-logout">ออกจากระบบ</button></form>`
      : `<button type="button" class="eco-item eco-logout" data-eco-logout="${esc(logout.url)}" data-eco-after="${esc(logout.after)}">ออกจากระบบ</button>`;

  return (
    `<details class="eco-pop eco-user"><summary aria-label="เมนูบัญชีของ ${esc(label)}">${avatar}<span class="eco-user-name">${esc(label)}</span></summary>` +
    `<div class="eco-panel"><div class="eco-who"><strong>${esc(label)}</strong><span>${esc(user.email)}</span>` +
    (role && role !== 'free' ? `<span class="eco-role eco-role-${role}">${role}</span>` : '') +
    `</div>${menu.map((m) => `<a class="eco-item" href="${esc(m.href)}"${current(m.current)}>${esc(m.label)}</a>`).join('')}${logoutHtml}</div></details>`
  );
}

export function renderEcoNav({ site, brand, links, cart, account }: EcoNavOptions): string {
  const sites = SITES.map(
    // อยู่ในเว็บนั้นแล้วให้ลิงก์กลับ / ของโดเมนเดิม (ร้านค้ามีสองโดเมน — ย้ายโดเมนจะทำให้ตะกร้าและการล็อกอินหลุด)
    (s) => `<li><a href="${s.site === site ? '/' : s.href}"${s.site === site ? ' aria-current="true"' : ''}>${s.label}</a></li>`,
  ).join('');
  const projects = PROJECTS.map((p) => `<li><a href="${p.href}">${p.label}</a></li>`).join('');
  const cartHtml = !cart
    ? ''
    : `<a class="eco-cart" href="${esc(cart.href)}" aria-label="${esc(cart.label)}${cart.count ? ` ${cart.count} รายการ` : ''}"${current(cart.current)}>${CART_ICON}<span class="eco-cart-label">${esc(cart.label)}</span>${cart.count ? `<span class="eco-count">${Math.floor(cart.count)}</span>` : ''}</a>`;

  return (
    `<div class="eco-nav">` +
    `<button type="button" class="eco-toggle" aria-expanded="false" aria-controls="eco-drawer" aria-label="เมนู"><span aria-hidden="true">☰</span></button>` +
    `<a class="eco-brand" href="${esc(brand.href)}">${esc(brand.label)}</a>` +
    `<div class="eco-drawer" id="eco-drawer">` +
    `<nav class="eco-local" aria-label="เมนูหลัก"><ul>${links.map((l) => `<li><a href="${esc(l.href)}"${current(l.current)}>${esc(l.label)}</a></li>`).join('')}</ul></nav>` +
    `<nav class="eco-sites" aria-label="เว็บในเครือ"><ul>${sites}${projects ? `<li><details class="eco-pop eco-projects"><summary>โปรเจกต์</summary><ul class="eco-panel">${projects}</ul></details></li>` : ''}</ul></nav>` +
    `</div>` +
    `<div class="eco-actions">${cartHtml}</div>` +
    `<div class="eco-account" data-eco-account>${account ? renderEcoAccount(account) : ''}</div>` +
    `</div>`
  );
}

export const ECO_NAV_CSS = `
.eco-nav {
  --eco-pad: clamp(1rem, 2.5vw, 3rem);
  position: sticky; top: -40px; z-index: 40; box-sizing: border-box; width: 100%;
  display: grid; grid-template-columns: auto minmax(0, 1fr) auto; grid-template-rows: 40px 60px; align-items: center; column-gap: 2rem;
  padding: 0 max(var(--eco-pad), calc((100% - 1680px) / 2 + var(--eco-pad)));
  background: linear-gradient(#f7f8fa 39px, #e2e4e8 39px, #e2e4e8 40px, #fff 40px);
  border-bottom: 1px solid #e2e4e8;
  font-family: Noto Sans Thai, Sarabun, -apple-system, BlinkMacSystemFont, Segoe UI, Thonburi, Tahoma, system-ui, sans-serif;
  font-size: 15px; line-height: 1.5; text-align: left; color: #1a1a1a;
}
.eco-nav *, .eco-nav *::before, .eco-nav *::after { box-sizing: border-box; }
.eco-nav ul { list-style: none; margin: 0; padding: 0; }
.eco-nav li { margin: 0; }
.eco-nav a { color: #1f2937; text-decoration: none; }
.eco-nav a:hover { color: #1a5fce; text-decoration: none; }
.eco-nav :focus-visible { outline: 2px solid #1f6feb; outline-offset: 2px; border-radius: 4px; }
.eco-nav nav { display: block; margin: 0; padding: 0; background: none; border: 0; position: static; }
.eco-drawer { display: contents; }
.eco-toggle { display: none; }

.eco-nav .eco-sites { grid-area: 1 / 1 / 2 / 3; align-self: stretch; }
.eco-sites > ul { display: flex; align-items: stretch; gap: 1.5rem; height: 39px; }
.eco-sites > ul > li { display: flex; align-items: center; }
.eco-nav .eco-sites > ul > li > a, .eco-nav .eco-projects summary { display: flex; align-items: center; height: 100%; font-size: 13.5px; font-weight: 500; color: #4b5563; border-bottom: 2px solid transparent; }
.eco-nav .eco-sites > ul > li > a:hover, .eco-nav .eco-projects summary:hover { color: #1a5fce; }
.eco-nav .eco-sites a[aria-current=true] { color: #1a5fce; font-weight: 700; border-bottom-color: #1f6feb; }
.eco-projects { height: 100%; }
.eco-projects summary::after { content: attr(data-caret); margin-left: 7px; width: 6px; height: 6px; border: solid currentColor; border-width: 0 1.5px 1.5px 0; transform: rotate(45deg) translateY(-2px); }

.eco-nav .eco-brand { grid-area: 2 / 1; font-size: 20px; font-weight: 700; color: #1f6feb; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.eco-nav .eco-local { grid-area: 2 / 2; min-width: 0; }
.eco-local ul { display: flex; flex-wrap: wrap; column-gap: 1.5rem; }
.eco-local a { display: inline-block; padding: 6px 0; font-weight: 500; border-bottom: 2px solid transparent; }
.eco-nav .eco-local a[aria-current=page] { color: #1a5fce; border-bottom-color: #1f6feb; }
.eco-actions { grid-area: 2 / 3; justify-self: end; display: flex; }
.eco-account { grid-area: 1 / 3; justify-self: end; display: flex; align-items: center; min-height: 39px; }

.eco-nav .eco-cart { display: inline-flex; align-items: center; justify-content: center; gap: 6px; min-width: 44px; min-height: 44px; padding: 0 6px; font-weight: 500; }
.eco-nav .eco-cart[aria-current=page] { color: #1a5fce; }
.eco-count { min-width: 20px; padding: 0 6px; border-radius: 999px; background: #1f6feb; color: #fff; font-size: 12px; font-weight: 700; line-height: 20px; text-align: center; }

.eco-nav .eco-login { display: inline-block; padding: 3px 14px; border-radius: 6px; background: #1f6feb; color: #fff; font-size: 13.5px; font-weight: 600; white-space: nowrap; }
.eco-nav .eco-login:hover { background: #1a5fce; color: #fff; }

.eco-pop { position: relative; }
.eco-pop summary { cursor: pointer; list-style: none; user-select: none; }
.eco-pop summary::-webkit-details-marker { display: none; }
.eco-nav .eco-panel { position: absolute; top: 100%; z-index: 50; min-width: 200px; padding: 6px; background: #fff; border: 1px solid #e2e4e8; border-radius: 8px; box-shadow: 0 8px 24px rgba(17, 24, 39, 0.12); }
.eco-projects .eco-panel { left: 0; }
.eco-user .eco-panel { right: 0; min-width: 240px; }
.eco-nav .eco-panel a, .eco-nav .eco-item { display: block; width: 100%; min-height: 0; margin: 0; padding: 8px 12px; border: 0; border-radius: 6px; background: none; font: inherit; font-size: 14px; font-weight: 500; text-align: left; color: #1f2937; cursor: pointer; }
.eco-nav .eco-panel a:hover, .eco-nav .eco-item:hover { background: #f5f8ff; color: #1a5fce; }
.eco-nav .eco-panel form { margin: 0; }
.eco-nav .eco-logout { color: #b02a2a; }
.eco-nav .eco-logout:hover { background: #fbe6e6; color: #8f1f1f; }
.eco-user summary { display: flex; align-items: center; gap: 8px; min-height: 36px; font-size: 13.5px; font-weight: 600; }
.eco-user-name { max-width: 180px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.eco-nav .eco-avatar { display: inline-flex; flex: none; align-items: center; justify-content: center; width: 28px; height: 28px; border-radius: 50%; object-fit: cover; background: #1f6feb; color: #fff; font-size: 13px; font-weight: 700; }
.eco-who { display: flex; flex-direction: column; align-items: flex-start; gap: 2px; padding: 8px 12px 10px; margin-bottom: 6px; border-bottom: 1px solid #e2e4e8; overflow-wrap: anywhere; }
.eco-who span { font-size: 13px; color: #4b5563; }
.eco-who .eco-role { padding: 0 6px; border: 1px solid #cdd5e0; border-radius: 4px; font-size: 12px; text-transform: uppercase; }
.eco-who .eco-role-pro { color: #1a5fce; border-color: #b6cbe8; }
.eco-who .eco-role-admin { color: #8a6a00; border-color: #e6d28a; }
.eco-who .eco-role-super_admin { color: #b02a2a; border-color: #e8b6b6; }

@media (max-width: 1099px) {
  .eco-nav { top: 0; grid-template-columns: auto minmax(0, 1fr) auto auto; grid-template-rows: 56px auto; column-gap: 8px; padding: 0 12px; background: #fff; }
  .eco-nav.eco-js .eco-toggle { grid-area: 1 / 1; display: inline-flex; align-items: center; justify-content: center; width: 44px; height: 44px; min-height: 0; margin: 0; padding: 0; border: 1px solid #cdd5e0; border-radius: 8px; background: #fff; color: #111827; font-size: 18px; cursor: pointer; }
  .eco-nav .eco-brand { grid-area: 1 / 2; font-size: 17px; }
  .eco-actions { grid-area: 1 / 3; }
  .eco-account { grid-area: 1 / 4; min-height: 44px; }
  .eco-cart-label { display: none; }
  .eco-cart .eco-count { margin-left: -10px; margin-top: -16px; }
  .eco-nav .eco-login { padding: 6px 10px; font-size: 13px; }
  .eco-user summary { justify-content: center; min-width: 44px; min-height: 44px; }
  .eco-user-name { display: none; }
  .eco-drawer { grid-area: 2 / 1 / 3 / 5; display: block; padding-bottom: 12px; }
  .eco-nav.eco-js .eco-drawer { display: none; }
  .eco-nav.eco-js.eco-open .eco-drawer { display: block; max-height: calc(100vh - 56px); max-height: calc(100dvh - 56px); overflow-y: auto; }
  .eco-local ul { display: block; }
  .eco-nav .eco-local a { display: block; padding: 10px 12px; border: 0; border-radius: 6px; }
  .eco-nav .eco-local a[aria-current=page] { background: #f5f8ff; }
  .eco-nav .eco-sites { margin-top: 8px; padding-top: 8px; border-top: 1px solid #e2e4e8; }
  .eco-sites > ul { display: block; height: auto; }
  .eco-sites > ul > li { display: block; }
  .eco-nav .eco-sites > ul > li > a, .eco-nav .eco-projects summary { height: auto; padding: 10px 12px; font-size: 14px; border: 0; }
  /* หน้าที่ไม่มี doctype (quirks mode) จะยืด height: 100% ผิดขนาด จึงต้องคืนเป็น auto */
  .eco-nav .eco-projects { height: auto; }
  .eco-nav .eco-projects .eco-panel { position: static; border: 0; box-shadow: none; padding: 0 0 0 16px; }
}
@media (max-width: 399px) {
  .eco-nav { column-gap: 6px; padding: 0 8px; }
  .eco-nav .eco-brand { font-size: 15px; line-height: 1.2; white-space: normal; }
}
`;

export const ECO_NAV_JS = `(function () {
  var nav = document.querySelector('.eco-nav');
  if (!nav || nav.classList.contains('eco-js')) return;
  var toggle = nav.querySelector('.eco-toggle');
  nav.classList.add('eco-js');
  function setMenu(open) {
    nav.classList.toggle('eco-open', open);
    toggle.setAttribute('aria-expanded', String(open));
  }
  function closePops(except) {
    nav.querySelectorAll('details.eco-pop[open]').forEach(function (d) { if (d !== except) d.open = false; });
  }
  toggle.addEventListener('click', function () { setMenu(!nav.classList.contains('eco-open')); });
  document.addEventListener('click', function (e) {
    var pop = e.target.closest ? e.target.closest('details.eco-pop') : null;
    closePops(pop);
    var out = e.target.closest ? e.target.closest('[data-eco-logout]') : null;
    if (out) {
      out.disabled = true;
      fetch(out.getAttribute('data-eco-logout'), { method: 'POST', credentials: 'include' })
        .catch(function () {})
        .then(function () { window.location.href = out.getAttribute('data-eco-after'); });
    }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key !== 'Escape') return;
    var openPop = nav.querySelector('details.eco-pop[open]');
    if (openPop) { openPop.open = false; openPop.querySelector('summary').focus(); return; }
    if (nav.classList.contains('eco-open')) { setMenu(false); toggle.focus(); }
  });
})();`;
