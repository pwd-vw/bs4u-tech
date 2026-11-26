/* BS4U-TECH Shared Footer — single source of truth
 * Host: https://www.bs4u-tech.com/bs4u-footer.js
 * Theme: เพิ่ม theme="light" สำหรับพื้นขาว (ค่าเริ่มต้น = สีเข้ม)
 * Usage: <script src="https://www.bs4u-tech.com/bs4u-footer.js" defer></script>
 *        <bs4u-footer></bs4u-footer>
 * Applicable sites: www, TERRA, IRIS, GROW, FTIA, SynthLab, Catalog
 */
(function () {
  'use strict';
  if (customElements.get('bs4u-footer')) return;

  const YEAR = new Date().getFullYear();

  const CSS = `
.bs4u-footer{background:#0e1008;border-top:1px solid rgba(140,160,80,.14);font-family:'Sarabun',system-ui,sans-serif;color:rgba(197,187,160,.68);margin-top:auto}
.bsf-inner{max-width:1240px;margin:0 auto;padding:3rem clamp(1rem,4vw,2.5rem) 0}
.bsf-grid{display:grid;grid-template-columns:1.5fr 1fr 1fr 1fr;gap:2.5rem;padding-bottom:2.5rem}
@media(max-width:768px){.bsf-grid{grid-template-columns:1fr 1fr;gap:2rem}}
@media(max-width:480px){.bsf-grid{grid-template-columns:1fr}}
.bsf-col-title{font-family:'JetBrains Mono','Courier New',monospace;font-size:.65rem;letter-spacing:.1em;text-transform:uppercase;color:rgba(150,140,110,.55);margin-bottom:1rem}
.bsf-brand-name{font-family:'Rajdhani','Impact',sans-serif;font-weight:700;font-size:1.25rem;letter-spacing:.15em;color:rgba(235,225,200,.94);margin-bottom:.2rem}
.bsf-brand-sub{font-size:.72rem;color:rgba(150,140,110,.55);letter-spacing:.05em;margin-bottom:.75rem}
.bsf-brand-desc{font-size:.83rem;color:rgba(197,187,160,.68);line-height:1.65}
.bsf-ecosystem-links{list-style:none;margin:0;padding:0;display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.5rem 1.25rem}
.bsf-ecosystem-links li a{font-size:.85rem;color:rgba(197,187,160,.68);text-decoration:none;transition:color .15s;display:inline-block}
.bsf-ecosystem-links li a:hover{color:#8ca050}
.bsf-links{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:.5rem}
.bsf-links li a{font-size:.85rem;color:rgba(197,187,160,.68);text-decoration:none;transition:color .15s}
.bsf-links li a:hover{color:#8ca050}
.bsf-social{display:flex;flex-direction:column;gap:.65rem}
.bsf-social-link{display:flex;align-items:center;gap:.6rem;font-size:.83rem;color:rgba(197,187,160,.68);text-decoration:none;transition:color .15s;line-height:1}
.bsf-social-link:hover{color:#8ca050}
.bsf-social-link svg{width:15px;height:15px;flex-shrink:0;opacity:.7}
.bsf-bottom{border-top:1px solid rgba(140,160,80,.1);padding:1rem 0;display:flex;align-items:center;gap:1.25rem;flex-wrap:wrap;font-family:'JetBrains Mono','Courier New',monospace;font-size:.68rem;color:rgba(150,140,110,.5)}
.bsf-bottom a{color:rgba(150,140,110,.5);text-decoration:none;transition:color .15s}
.bsf-bottom a:hover{color:rgba(197,187,160,.68)}
.bsf-spacer{margin-left:auto}
.bsf-light{background:#fff;border-top-color:#e2e4e8;font-family:'Noto Sans Thai','Sarabun',system-ui,sans-serif;color:#4b5563}
.bsf-light .bsf-inner{max-width:1680px;padding-left:clamp(1rem,2.5vw,3rem);padding-right:clamp(1rem,2.5vw,3rem)}
.bsf-light .bsf-col-title{font-family:inherit;font-size:.8125rem;font-weight:700;letter-spacing:.02em;color:#111827}
.bsf-light .bsf-brand-name{font-family:inherit;letter-spacing:0;color:#1f6feb}
.bsf-light .bsf-brand-sub,.bsf-light .bsf-brand-desc{color:#4b5563}
.bsf-light .bsf-brand-sub{font-size:.8125rem}
.bsf-light .bsf-ecosystem-links li a,.bsf-light .bsf-links li a,.bsf-light .bsf-social-link{color:#1f2937}
.bsf-light .bsf-ecosystem-links li a:hover,.bsf-light .bsf-links li a:hover,.bsf-light .bsf-social-link:hover{color:#1f6feb}
.bsf-light .bsf-bottom{border-top-color:#e2e4e8;font-family:inherit;font-size:.8125rem;color:#4b5563}
.bsf-light .bsf-bottom a{color:#1f6feb}
.bsf-light .bsf-bottom a:hover{color:#1a5fce}
`;

  const ICON_LINE = `<svg viewBox="0 0 32 32" fill="currentColor"><path d="M16 4C9.4 4 4 8.5 4 14c0 5 4.2 9.2 10 10.1l-1.4 5.2 6-3.3c.4.1.9.1 1.4.1 6.6 0 12-4.5 12-10S22.6 4 16 4zm-3.2 12.5H9.2V10h1.7v4.8h1.9v1.7zm2.5 0h-1.7V10h1.7v6.5zm5.3 0h-1.7l-2.2-3v3h-1.7V10h1.7l2.2 3.1V10h1.7v6.5zm4.6-4.8H23v.9h2.2v1.7H23v.5h2.2v1.7h-3.9V10h3.9v1.7z"/></svg>`;
  const ICON_FB = `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M24 12.073C24 5.405 18.627 0 12 0S0 5.405 0 12.073C0 18.1 4.388 23.094 10.125 24v-8.437H7.078v-3.49h3.047v-2.66c0-3.025 1.792-4.697 4.533-4.697 1.312 0 2.686.236 2.686.236v2.97h-1.513c-1.491 0-1.956.93-1.956 1.884v2.267h3.328l-.532 3.49h-2.796V24C19.612 23.094 24 18.1 24 12.073z"/></svg>`;
  const ICON_IG = `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2.163c3.204 0 3.584.012 4.85.07 3.252.148 4.771 1.691 4.919 4.919.058 1.265.069 1.645.069 4.849 0 3.205-.012 3.584-.069 4.849-.149 3.225-1.664 4.771-4.919 4.919-1.266.058-1.644.07-4.85.07-3.204 0-3.584-.012-4.849-.07-3.26-.149-4.771-1.699-4.919-4.92-.058-1.265-.07-1.644-.07-4.849 0-3.204.013-3.583.07-4.849.149-3.227 1.664-4.771 4.919-4.919 1.266-.057 1.645-.069 4.849-.069zM12 0C8.741 0 8.333.014 7.053.072 2.695.272.273 2.69.073 7.052.014 8.333 0 8.741 0 12c0 3.259.014 3.668.072 4.948.2 4.358 2.618 6.78 6.98 6.98C8.333 23.986 8.741 24 12 24c3.259 0 3.668-.014 4.948-.072 4.354-.2 6.782-2.618 6.979-6.98.059-1.28.073-1.689.073-4.948 0-3.259-.014-3.667-.072-4.947-.196-4.354-2.617-6.78-6.979-6.98C15.668.014 15.259 0 12 0zm0 5.838a6.162 6.162 0 100 12.324 6.162 6.162 0 000-12.324zM12 16a4 4 0 110-8 4 4 0 010 8zm6.406-11.845a1.44 1.44 0 100 2.881 1.44 1.44 0 000-2.881z"/></svg>`;
  const ICON_TT = `<svg viewBox="0 0 24 24" fill="currentColor"><path d="M19.59 6.69a4.83 4.83 0 01-3.77-4.25V2h-3.45v13.67a2.89 2.89 0 01-2.88 2.5 2.89 2.89 0 01-2.89-2.89 2.89 2.89 0 012.89-2.89c.28 0 .54.04.79.1V9.01a6.33 6.33 0 00-.79-.05 6.34 6.34 0 00-6.34 6.34 6.34 6.34 0 006.34 6.34 6.34 6.34 0 006.33-6.34V8.82a8.27 8.27 0 004.83 1.55V6.92a4.85 4.85 0 01-1.06-.23z"/></svg>`;

  const html = `<style>${CSS}</style>
<footer class="bs4u-footer">
  <div class="bsf-inner">
    <div class="bsf-grid">

      <div>
        <div class="bsf-brand-name">⬡ BS4U-TECH</div>
        <div class="bsf-brand-sub">PWD Vision Works Ecosystem</div>
        <p class="bsf-brand-desc">แพลตฟอร์ม Cloud IoT และนวัตกรรมจาก PWD Vision Works</p>
      </div>

      <div>
        <div class="bsf-col-title">Our Ecosystem</div>
        <ul class="bsf-ecosystem-links">
          <li><a href="https://www.bs4u-tech.com">Home</a></li>
          <li><a href="https://terra.bs4u-tech.com">TERRA</a></li>
          <li><a href="https://iris.bs4u-tech.com">IRIS</a></li>
          <li><a href="https://grow.bs4u-tech.com">GROW</a></li>
          <li><a href="https://ftia.bs4u-tech.com">FTIA</a></li>
          <li><a href="https://synthlab.bs4u-tech.com">SynthLab</a></li>
          <li><a href="https://catalog.bs4u-tech.com">Shop</a></li>
        </ul>
      </div>

      <div>
        <div class="bsf-col-title">Company</div>
        <ul class="bsf-links">
          <li><a href="https://pwdvisionworks.com" target="_blank" rel="noopener">pwdvisionworks.com</a></li>
          <li><a href="https://pwdvisionworks.co.th" target="_blank" rel="noopener">pwdvisionworks.co.th</a></li>
          <li><a href="https://pwdvisionworks.com/contactus" target="_blank" rel="noopener">ติดต่อเรา</a></li>
          <li><a href="mailto:contact@pwdvisionworks.com">contact@pwdvisionworks.com</a></li>
        </ul>
      </div>

      <div>
        <div class="bsf-col-title">ติดต่อ / Social</div>
        <div class="bsf-social">
          <a href="https://line.me/R/ti/p/@104emsoo" class="bsf-social-link" target="_blank" rel="noopener">${ICON_LINE}LINE @104emsoo</a>
          <a href="https://www.facebook.com/pwdvisionworks" class="bsf-social-link" target="_blank" rel="noopener">${ICON_FB}Facebook</a>
          <a href="https://www.instagram.com/pwdvisionworks" class="bsf-social-link" target="_blank" rel="noopener">${ICON_IG}Instagram</a>
          <a href="https://www.tiktok.com/@computervision" class="bsf-social-link" target="_blank" rel="noopener">${ICON_TT}TikTok</a>
        </div>
      </div>

    </div>
    <div class="bsf-bottom">
      <span>© ${YEAR} PWD Vision Works Co., Ltd. All rights reserved.</span>
      <a href="https://pwdvisionworks.com/privacy-policy" target="_blank" rel="noopener">Privacy Policy</a>
      <span class="bsf-spacer"></span>
      <span>Powered by PWD Vision Works</span>
    </div>
  </div>
</footer>`;

  customElements.define('bs4u-footer', class extends HTMLElement {
    connectedCallback() {
      this.innerHTML = html;
      // <bs4u-footer theme="light"> = พื้นขาว; ไม่ใส่ attribute = สีเข้มเหมือนเดิม
      if (this.getAttribute('theme') === 'light') {
        this.querySelector('.bs4u-footer').classList.add('bsf-light');
      }
    }
  });
})();
