# Handoff: TERRA Blog Theme (Earth/Military Skin)

## Overview
Restyle of `terra.bs4u-tech.com/blog` (index) and post detail pages (e.g. `/blog/rust/ep04-http-server`) into an "earth / military" dark theme derived from the PWD Vision Works AICAM design system. Purpose: showcase TERRA's build-in-public dev log, drive readers to the `blueprint`, `dashboard`, and `lab` pages, and cross-link hardware mentions to pwdvisionworks.com product pages.

## About the Design Files
The bundled file (`Terra Blog.dc.html`) is a **design reference built in HTML** — a working prototype of look, layout, and interaction, not production code to paste in. The task is to **recreate this design in TERRA's existing site stack** (whatever framework/templating it currently uses — recreate the HTML/CSS structure and behavior described below using its conventions, components, and routing), not to ship this file as-is.

## Fidelity
**High-fidelity.** Colors, type, spacing, and layout below are final. Recreate pixel-close using the target codebase's own component/styling system.

## Screens / Views

### 1. Blog Index (`/blog`)
- **Purpose**: List all TERRA dev-log episodes; surface latest post; let readers filter by tag; drive to blueprint/lab/pwdvisionworks.
- **Top nav** (sticky, 68px tall, `--bg-panel` fill, 1px bottom border `--border-card`): left = hex logo mark (⬡) + "TERRA" wordmark (Rajdhani 700, 22px, tracked 0.08em) + nav links (Home ◉ / Blueprint ◧ / Dashboard ▦ / Blog ◎ active / Lab ⊟), each 12px uppercase tracked label, `--text-secondary`, active item gets `rgba(200,168,50,0.12)` bg + 1px `--border-card` + `--text-primary`. Right = "PWD VISION WORKS ⟶" outlined button (1px `--border-bright`, `--cyan` text, 12px bold tracked) linking to pwdvisionworks.com.
- **Hero** (max-width 1180px centered, padding 72px/32px/48px):
  - Live-status row: 8px pulsing green dot + "ACTIVE DEVELOPMENT · BUILD IN PUBLIC" (JetBrains Mono 12px, tracked 0.12em, `--green`)
  - H1 "TERRA Lab" — Rajdhani 700, `clamp(40px,7vw,76px)`, line-height 1.02
  - Intro paragraph, Thai copy, max-width 680px, 18px, `--text-secondary`
  - Stack badges row: pill tags (ESP32, Rust, Raspberry Pi 5, Cloudflare Workers) — 1px `--border-card`, `--bg-panel` fill, mono 12px `--mil-tan`
  - Two outline CTA buttons: "ดู System Blueprint →" (bright border, cyan text) and "แผนทดสอบเซนเซอร์ →" (dim border, secondary text)
- **Featured episode card**: 2-col grid (1.1fr/0.9fr), `--bg-panel` fill, 1px `--border-card`, 8px radius, card shadow. Left: ep label (mono, cyan) + PUBLISHED badge, H2 title (Rajdhani 700, 30px), excerpt, tag chips, date/read-time footer (mono, muted). Right: image placeholder panel on `--bg-surface`.
- **Filter + grid** ("ALL EPISODES" label + tag chip row: All/Rust/Sensors/Networking/MQTT/Power — active chip gets bright border + cyan text): responsive card grid, `minmax(320px,1fr)`, 20px gap. Each card: ep label + status badge (PUBLISHED green / PLANNED amber), H3 title (19px Rajdhani 600), excerpt (13px secondary), tag chips, date/read-time footer with top divider.
- **CTA band**: full-width `--bg-panel` strip, top border, heading + subcopy left, "ติดต่อ PWD Vision Works ⟶" filled-outline button right, linking to pwdvisionworks.com.
- **Footer**: centered, muted, mono 12px copyright line.

### 2. Post Detail (`/blog/{slug}`, e.g. `/blog/rust/ep04-http-server`)
- **Purpose**: Full dev-log article with code samples, optional hardware callout linking to a PWD Vision Works product, and prev/next episode nav.
- **Layout**: max-width 820px centered, padding 56px/32px/100px.
- Breadcrumb: "TERRA Lab › EP04" (mono 12px, muted, first segment clickable → back to index)
- Ep label + status badge row, H1 title (Rajdhani 700, `clamp(28px,4vw,42px)`), tag chips, date/read-time (mono, muted)
- Hero image placeholder (min-height 220px, `--bg-surface`, dashed bright border)
- Body sections: each has H3 heading (Rajdhani 600, 20px) + either a text paragraph (15.5px, line-height 1.75, `--text-secondary`, preserves line breaks) or a code block (`<pre>`, `--bg-surface` fill, 1px `--border-card`, mono 13px, `--mil-sand` text, horizontal scroll)
- Optional hardware callout box (`--bg-panel`, 1px `--border-card`, 8px radius): "HARDWARE USED IN THIS EPISODE" label (mono, muted) + product name (Rajdhani 600, 17px) left; "ดูสินค้าที่ PWD Vision Works ⟶" button right, links to the specific pwdvisionworks.com product page.
- Prev/Next footer nav: two-column, top border divider, "← PREV" / "NEXT →" mono labels (muted) above cyan link titles.

## Interactions & Behavior
- Clicking a post card / featured card → navigates to that post's detail view; clicking breadcrumb "TERRA Lab" or nav "BLOG" → back to index.
- Tag chip click → filters the grid to posts containing that tag (client-side filter, no page reload assumed necessary but fine if implemented as a real route/query param).
- Prev/Next on detail page → navigates to adjacent post in publish order.
- Status badges: `PUBLISHED` (green: bg `--green-dim`, border `rgba(122,182,72,0.35)`, text `--green`) vs `PLANNED` (amber: bg `--amber-dim`, border `rgba(212,132,26,0.35)`, text `--amber`) — planned posts still show a card/preview but with placeholder body text ("กำลังพัฒนา").
- No animations beyond the live-status pulsing dot (`pulseDot`: scale 1→0.85 + opacity 1→0.4, 2s infinite ease) and a shimmer keyframe reserved for future loading skeletons.
- Responsive: card grid uses `auto-fill, minmax(320px,1fr)` — collapses to single column under ~360px viewport width. Nav should collapse into a hamburger/drawer below ~900px (not built in the prototype — needs to be added for production).

## State Management
- `view`: `'list' | 'post'` — which screen is shown.
- `activeTag`: currently selected filter chip id (`'all'` default).
- `activePostId`: id of the post being viewed in detail.
- Post data model (see Assets/data below) is currently hardcoded in the prototype; production should source this from TERRA's actual CMS/markdown content pipeline, keeping the same fields.

### Post data shape
```
{
  id, epLabel,            // "EP04"
  published: bool,         // controls status badge
  featured: bool,
  title, excerpt,
  tags: string[],           // ids into a tag→label map (rust, sensors, networking, mqtt, power, esp32)
  date, readTime,
  productLabel?, productUrl?,  // hardware callout, links to pwdvisionworks.com
  sections: [{ heading, type: 'text'|'code', body }]
}
```

## Design Tokens

### Colors (earth/military palette, derived from AICAM's military direction overlay)
| Token | Value | Use |
|---|---|---|
| `--bg-void` | `#0e1008` | page background |
| `--bg-panel` | `#161a0c` | nav, cards, CTA band |
| `--bg-surface` | `#1e2414` | elevated / image placeholders |
| `--bg-hover` | `#252e18` | hover fill |
| `--border-dim` | `rgba(140,160,80,0.14)` | subtle dividers |
| `--border-card` | `rgba(140,160,80,0.24)` | card/nav borders |
| `--border-bright` | `rgba(180,200,80,0.55)` | emphasis borders, active states |
| `--cyan` (accent, olive-amber) | `#c8a832` | brand accent, links, active nav, ep labels |
| `--cyan-dim` | `rgba(200,168,50,0.65)` | dimmed accent |
| `--green` | `#7ab648` | success / published / live dot |
| `--green-dim` | `rgba(122,182,72,0.15)` | published badge fill |
| `--amber` | `#d4841a` | warning / planned |
| `--amber-dim` | `rgba(212,132,26,0.16)` | planned badge fill |
| `--red` | `#c23232` | error (reserved, unused in blog) |
| `--text-primary` | `rgba(235,225,200,0.94)` | headings, primary text |
| `--text-secondary` | `rgba(197,187,160,0.68)` | body copy |
| `--text-muted` | `rgba(150,140,110,0.55)` | timestamps, labels |
| `--mil-tan` | `#c4a882` | stack badges |
| `--mil-sand` | `#d9c9a8` | code block text |

### Typography
| Role | Stack | Notes |
|---|---|---|
| Display (H1/H2/H3, brand) | Rajdhani, 600–700 | tracked 0.01–0.08em on large sizes |
| UI / body | Inter, 400–800 | base 15px, line-height 1.6 |
| Data / mono | JetBrains Mono | ep labels, dates, badges, code |
| Thai copy | Sarabun | body paragraphs in Thai |

### Spacing / Shape
- Radii: `--radius-sm 4px` (badges, chips), `--radius-md 8px` (cards, panels), `--radius-lg 12px` (large containers)
- Card shadow: `0 1px 8px rgba(0,0,0,0.5)`
- Content max-width: 1180px (index), 820px (post detail)
- Grid gap: 20px (post cards), 8px (chips/badges)

## Assets
- Logo mark: unicode `⬡` glyph (no image asset) + "TERRA" wordmark in Rajdhani — matches AICAM's convention of unicode geometric glyphs as icons (no icon font/SVGs in this theme).
- Nav glyphs: ◉ Home, ◧ Blueprint, ▦ Dashboard, ◎ Blog, ⊟ Lab — all Unicode, inline text, no image files.
- Hero and post images are **placeholders only** in the prototype (dashed-border boxes with descriptive labels) — production needs real photos: wiring/board shots per episode, ESP32-S3 hero shot for the featured card.
- Fonts loaded via Google Fonts: Rajdhani (500/600/700), Inter (400–800), JetBrains Mono (400–600), Sarabun (400–700).

## Files
- `Terra Blog.dc.html` — the full prototype (blog index + post detail, single file, both views toggled by internal state). Reference this for exact structure, inline styles, and copy.
