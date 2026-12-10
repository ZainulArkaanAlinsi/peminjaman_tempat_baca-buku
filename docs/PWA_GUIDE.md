# PWA guide

Files: `backend/public/manifest.webmanifest`, `backend/public/sw.js`, icons in
`backend/public/icons/`, offline page `resources/views/offline.blade.php`, client logic
`resources/js/components/library/pwa.tsx`.

## Install
Chrome/Edge/Android show **Pasang** (our banner, dismissible, public pages only — not in the
admin) after the browser's install criteria are met. iOS Safari: Share → Add to Home Screen.

## Caching rules
| Request | Strategy |
|---|---|
| `/build/*` (hashed assets), icons, uploaded covers, fonts, Open Library covers | cache first |
| Public HTML pages (home, catalogue, book pages, info pages) | network first, cached copy if offline, else `/offline` |
| `/api/*`, `/akun/*`, `/admin/*`, `/settings/*`, `/baca/*`, auth pages, Inertia JSON (`X-Inertia`), non-GET | never cached |
| Any response with `Cache-Control: private` or `no-store` (all pages for signed-in users) | never cached |

Borrowing, favorites and reviews need the network; the app shows an offline banner and never
pretends an action succeeded.

## Updates
Bump `VERSION` in `sw.js` when the caching logic changes (old caches are deleted on activate).
Asset updates need no bump: new builds have new hashed filenames. When a new worker is waiting,
users see **Versi baru tersedia → Muat ulang**.
