# BhuVetra — India's Verified Real Estate Operating System (PWA)

This package contains the complete starter architecture for **BhuVetra**:
- `index.html`, `src/styles.css`, `src/app.js` — Interactive 9-Panel PWA prototype (Buyer/NRI, Owner/JV, Advisor/CP OS, Academy LMS, Telecaller & AI, Site Ops, Legal & Registry, Builder Admin, Super Admin OS)
- `manifest.json` & `sw.js` — Offline-first Progressive Web App configuration
- `public/icons/icon.svg` — BhuVetra brand icon (`#0F2A44`, `#0E9F6E`, `#D4AF37`)
- `supabase/schema.sql` — Full PostgreSQL / Supabase schema covering LGD Geo-Tree, multi-tenant RLS, inventory & atomic holds, lead protection locks, legal vault, commissions, LMS academy, fraud flags, and audit logs
- `src/data/india_units_and_terms.json` — Pan-India area units, languages, and state sub-district terminology
- `src/data/glossary.json` — Built-in real estate legal/unit/tax glossary
- `docs/BLUEPRINT.md` — Master Consolidated Blueprint

## Quick Start
1. Push this folder to your GitHub repository (`Lokanadham-lab/bhuvetra-pwa`).
2. Run `supabase/schema.sql` in your Supabase SQL Editor.
3. Deploy via Vercel or open `index.html` over a local server (`npx serve .`).
